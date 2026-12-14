#!/usr/bin/env bash
# Likh4ry lab: install the Wazuh all-in-one (server, indexer, dashboard).
# Run INSIDE wazuh-srv as your normal user. Safe to re-run.
# Run this BEFORE 03_setup_target.sh: it creates the agent group the target joins.
# Sources: https://documentation.wazuh.com/current/quickstart.html
#          https://documentation.wazuh.com/current/user-manual/user-administration/password-management.html
set -euo pipefail

MGMT_IP=${MGMT_IP:-192.168.56.20}
BRANCH=${WAZUH_BRANCH:-4.14}
HEAP=${INDEXER_HEAP:-2g}          # indexer JVM heap; use 1g or 1536m if the VM swaps heavily
SWAP_GB=${SWAP_GB:-4}
AGENT_GROUP=${AGENT_GROUP:-lab-targets}
DIR=${INSTALL_DIR:-$HOME/wazuh-install}
BASE_URL=https://packages.wazuh.com/$BRANCH
TAR=$DIR/wazuh-install-files.tar
CREDS=$DIR/credentials.txt
SERVICES=(wazuh-indexer wazuh-manager filebeat wazuh-dashboard)

log() { printf '\n==> %s\n' "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
retry() {   # attempts delay command...
  local n=$1 delay=$2 i; shift 2
  for ((i = 1; i <= n; i++)); do
    "$@" && return 0
    ((i == n)) || sleep "$delay"
  done
  return 1
}
installed() { [[ $(dpkg-query -W -f='${db:Status-Status}' "$1" 2>/dev/null) == installed ]]; }

[[ $EUID -ne 0 ]] || die "Run as your normal user; the script uses sudo where needed."
[[ $(hostname) == wazuh-srv ]] || die "This must run inside wazuh-srv, not on $(hostname)."
ip -4 -o addr show | grep -qF " $MGMT_IP/" || die "$MGMT_IP is not configured on this machine."
cloud-init status --wait >/dev/null 2>&1 || true

# No global umask 077: sudo would pass it on to the package installs.
mkdir -p "$DIR"
chmod 700 "$DIR"

# ---------- swap (safety margin on a 6 GB VM) ----------
if ((SWAP_GB > 0)) && [[ -z $(swapon --show --noheadings) ]]; then
  log "Creating a ${SWAP_GB} GB swap file"
  [[ -f /swapfile ]] || sudo fallocate -l "${SWAP_GB}G" /swapfile
  sudo chmod 600 /swapfile
  sudo mkswap /swapfile >/dev/null
  sudo swapon /swapfile
  grep -q '^/swapfile ' /etc/fstab || echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab >/dev/null
fi
printf 'vm.swappiness=1\nvm.max_map_count=262144\n' | sudo tee /etc/sysctl.d/90-likh4ry-wazuh.conf >/dev/null
sudo sysctl -q -p /etc/sysctl.d/90-likh4ry-wazuh.conf

# ---------- install ----------
present=0
for pkg in "${SERVICES[@]}"; do
  ! installed "$pkg" || present=$((present + 1))
done

if ((present == 0)); then
  log "Downloading the official installation assistant ($BRANCH)"
  sudo apt-get update
  sudo apt-get install -y curl
  curl -fsSL --retry 3 -o "$DIR/wazuh-install.sh" "$BASE_URL/wazuh-install.sh"
  log "Installing the Wazuh all-in-one (10 to 30 minutes)"
  # The assistant writes its files next to itself and prints the admin password:
  # hide it so that terminal screenshots stay safe.
  (cd "$DIR" && umask 022 && sudo bash ./wazuh-install.sh -a) 2>&1 | sed -u -E 's/(Password: ).*/\1[hidden]/' ||
    die "Installation failed. See /var/log/wazuh-install.log"
elif ((present < ${#SERVICES[@]})); then
  die "Partial installation found. Restore the 01-base-clean snapshot of wazuh-srv and run this again."
else
  log "Wazuh is already installed, skipping the installer"
fi
sudo test ! -f /var/log/wazuh-install.log || sudo chmod 600 /var/log/wazuh-install.log

# ---------- indexer heap ----------
jvm=/etc/wazuh-indexer/jvm.options
if ! sudo grep -qx -- "-Xms$HEAP" "$jvm" || ! sudo grep -qx -- "-Xmx$HEAP" "$jvm"; then
  log "Setting the indexer heap to $HEAP"
  sudo test -f "$jvm.orig" || sudo cp -p "$jvm" "$jvm.orig"
  sudo sed -i -E "s/^-Xms[0-9]+[kmgKMG]$/-Xms$HEAP/; s/^-Xmx[0-9]+[kmgKMG]$/-Xmx$HEAP/" "$jvm"
  restart_indexer=1
fi
# A small VM can exceed the default start timeout after a reboot.
sudo mkdir -p /etc/systemd/system/wazuh-indexer.service.d
printf '[Service]\nTimeoutStartSec=300\n' |
  sudo tee /etc/systemd/system/wazuh-indexer.service.d/likh4ry.conf >/dev/null

log "Enabling services at boot"
sudo systemctl daemon-reload
sudo systemctl enable "${SERVICES[@]}"
[[ ${restart_indexer:-0} == 0 ]] || sudo systemctl restart wazuh-indexer
sudo systemctl start "${SERVICES[@]}"

# ---------- agent group and custom rules ----------
if ! sudo /var/ossec/bin/agent_groups -l | grep -qw -- "$AGENT_GROUP"; then
  log "Creating agent group $AGENT_GROUP"
  sudo /var/ossec/bin/agent_groups -a -g "$AGENT_GROUP" -q
fi

rules=/var/ossec/etc/rules/likh4ry_rules.xml
new_rules=$(mktemp)
cat >"$new_rules" <<'EOF'
<group name="local,likh4ry,">
  <!-- 5710: SSH attempt for a user that does not exist -->
  <rule id="100100" level="12" frequency="5" timeframe="120">
    <if_matched_sid>5710</if_matched_sid>
    <same_source_ip />
    <description>Likh4ry: repeated SSH logins with unknown users from $(srcip)</description>
    <mitre><id>T1110</id></mitre>
    <group>authentication_failures,</group>
  </rule>

  <!-- 5760: SSH password rejected for an existing user -->
  <rule id="100101" level="12" frequency="5" timeframe="120">
    <if_matched_sid>5760</if_matched_sid>
    <same_source_ip />
    <description>Likh4ry: repeated failed SSH passwords from $(srcip)</description>
    <mitre><id>T1110</id></mitre>
    <group>authentication_failures,</group>
  </rule>

  <!-- File integrity events on the web root and SSH configuration -->
  <rule id="100102" level="10">
    <if_sid>550,553,554</if_sid>
    <field name="file">^/var/www/html/|^/etc/ssh/</field>
    <description>Likh4ry: monitored file changed, added or deleted: $(file)</description>
    <group>syscheck,</group>
  </rule>
</group>
EOF
if ! sudo cmp -s "$new_rules" "$rules"; then
  log "Installing custom rules"
  old_rules=$(mktemp)
  had_rules=0
  if sudo test -f "$rules"; then sudo cat "$rules" >"$old_rules"; had_rules=1; fi
  sudo install -o wazuh -g wazuh -m 660 "$new_rules" "$rules"
  if ! sudo /var/ossec/bin/wazuh-analysisd -t; then
    if ((had_rules)); then sudo install -o wazuh -g wazuh -m 660 "$old_rules" "$rules"
    else sudo rm -f "$rules"; fi
    die "Wazuh rejected the custom rules; the previous rules were restored."
  fi
  rm -f "$old_rules"
  sudo systemctl restart wazuh-manager
fi
rm -f "$new_rules"

# ---------- credentials ----------
# Replace the installer-generated passwords once (INF-13).
if [[ ! -f $DIR/.passwords-rotated ]]; then
  log "Rotating the generated passwords"
  umask 077
  sudo test -f "$TAR" || die "$TAR is missing, so the current API password is unknown."
  api_password=$(sudo tar -xOf "$TAR" wazuh-install-files/wazuh-passwords.txt |
    awk -F"'" '/api_username:/ {user=$2} /api_password:/ && user=="wazuh" {print $2; exit}')
  [[ -n $api_password ]] || die "Could not read the API password from $TAR."
  curl -fsSL --retry 3 -o "$DIR/wazuh-passwords-tool.sh" "$BASE_URL/wazuh-passwords-tool.sh"
  retry 30 10 sudo curl -ks -o /dev/null https://127.0.0.1:9200 || die "The indexer is not answering."
  sudo bash "$DIR/wazuh-passwords-tool.sh" -a -A -au wazuh -ap "$api_password" >"$DIR/rotation.log" 2>&1 ||
    die "Password change failed. Read $DIR/rotation.log (it may already contain new passwords)."
  sed -n -E 's/.*The password for (Wazuh API )?user ([^ ]+) is (.*)$/\1\2: \3/p' \
    "$DIR/rotation.log" >"$CREDS"
  grep -q '^admin: ' "$CREDS" || die "No admin password found in $DIR/rotation.log. Read it by hand."
  rm -f "$DIR/rotation.log"
  # The installer archive still holds the old, now useless, passwords.
  : >"$DIR/.passwords-rotated"
  sudo systemctl restart filebeat wazuh-dashboard
  umask 022
fi
sudo chmod 600 "$TAR" 2>/dev/null || true
sudo test ! -f /var/log/wazuh-passwords-tool.log || sudo chmod 600 /var/log/wazuh-passwords-tool.log

# Stop unplanned upgrades: the manager must never be older than its agents.
if [[ -f /etc/apt/sources.list.d/wazuh.list ]]; then
  sudo sed -i 's/^deb /#deb /' /etc/apt/sources.list.d/wazuh.list
fi

# ---------- check ----------
web_up() { [[ $(curl -ks -o /dev/null -w '%{http_code}' "https://$MGMT_IP/") =~ ^(200|302)$ ]]; }
retry 60 10 web_up || die "No dashboard at https://$MGMT_IP/. See: sudo journalctl -u wazuh-dashboard"
for svc in "${SERVICES[@]}"; do
  retry 12 10 systemctl is-active --quiet "$svc" || die "$svc is not running: sudo journalctl -u $svc"
done

version=$(dpkg-query -W -f='${Version}' wazuh-manager)
free -h
cat <<EOF

Wazuh $version is running.
Dashboard:    https://$MGMT_IP/   (self-signed certificate)
User:         admin
Passwords:    $CREDS   (view with: cat $CREDS)
Agent group:  $AGENT_GROUP

Keep $DIR private: it holds passwords and certificate keys. Never copy it into the repository.

Next: run 03_setup_target.sh on pup-target-web.
EOF
