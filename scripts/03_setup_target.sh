#!/usr/bin/env bash
# Likh4ry lab: Wazuh agent + INTENTIONALLY VULNERABLE test services.
# Run INSIDE pup-target-web as your normal user, while NAT is still on. Safe to re-run.
# Run 02_deploy_wazuh.sh on wazuh-srv first.
# Every weak service listens on the host-only address only. Never attach a bridged adapter.
# Source: https://documentation.wazuh.com/current/installation-guide/wazuh-agent/wazuh-agent-package-linux.html
set -euo pipefail

LAB_IP=${LAB_IP:-192.168.56.30}
MANAGER_IP=${MANAGER_IP:-192.168.56.20}
AGENT_GROUP=${AGENT_GROUP:-lab-targets}
WAZUH_VERSION=${WAZUH_VERSION:-4.14.11}   # must not be newer than the manager
OLD_HTTPD_IMAGE=httpd:2.4.49              # old on purpose: gives version-based CVE findings
CONTAINER=likh4ry-old-httpd
CONF=/var/ossec/etc/ossec.conf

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
apt_updated=0
apt_need() {   # install only what is missing, so re-runs work with NAT off
  local pkg missing=()
  for pkg in "$@"; do installed "$pkg" || missing+=("$pkg"); done
  ((${#missing[@]})) || return 0
  ((apt_updated)) || { sudo apt-get update; apt_updated=1; }
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y "${missing[@]}"
}

[[ $EUID -ne 0 ]] || die "Run as your normal user; the script uses sudo where needed."
[[ $(hostname) == pup-target-web ]] || die "This must run inside pup-target-web, not on $(hostname)."
ip -4 -o addr show | grep -qF " $LAB_IP/" || die "$LAB_IP is not configured on this machine."
cloud-init status --wait >/dev/null 2>&1 || true

# ========== Wazuh agent ==========
if ! installed wazuh-agent; then
  timeout 5 bash -c ">/dev/tcp/$MANAGER_IP/1515" 2>/dev/null ||
    die "Cannot reach $MANAGER_IP:1515. Start wazuh-srv and run 02_deploy_wazuh.sh first."
  log "Installing Wazuh agent $WAZUH_VERSION"
  apt_need curl gnupg
  curl -fsSL https://packages.wazuh.com/key/GPG-KEY-WAZUH |
    sudo gpg --dearmor --yes -o /usr/share/keyrings/wazuh.gpg
  sudo chmod 644 /usr/share/keyrings/wazuh.gpg
  echo 'deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main' |
    sudo tee /etc/apt/sources.list.d/wazuh.list >/dev/null
  sudo apt-get update
  sudo env WAZUH_MANAGER="$MANAGER_IP" WAZUH_AGENT_GROUP="$AGENT_GROUP" WAZUH_AGENT_NAME="$(hostname)" \
    apt-get install -y "wazuh-agent=$WAZUH_VERSION-1"
  sudo sed -i 's/^deb /#deb /' /etc/apt/sources.list.d/wazuh.list
fi
sudo apt-mark hold wazuh-agent >/dev/null
sudo grep -qF "<address>$MANAGER_IP</address>" "$CONF" ||
  die "$CONF does not point to $MANAGER_IP. Fix the <address> line and re-run."

if ! sudo test -s /var/ossec/etc/client.keys; then
  log "Enrolling the agent"
  sudo /var/ossec/bin/agent-auth -m "$MANAGER_IP" -G "$AGENT_GROUP" -A "$(hostname)" ||
    die "Enrollment failed. Does group $AGENT_GROUP exist on the manager?"
fi

# ========== vulnerable test services ==========
log "Installing the test services"
apt_need apache2 vsftpd openssl docker.io curl

# Let services bind to the lab address even if it comes up late at boot.
echo 'net.ipv4.ip_nonlocal_bind=1' | sudo tee /etc/sysctl.d/90-likh4ry.conf >/dev/null
sudo sysctl -q -p /etc/sysctl.d/90-likh4ry.conf

# ---------- Apache: version disclosure, TRACE, directory listing, weak TLS ----------
sudo mkdir -p /var/www/html/backup /etc/apache2/likh4ry
echo '<h1>PUP lab test server</h1><p>Intentionally vulnerable. Lab use only.</p>' |
  sudo tee /var/www/html/index.html >/dev/null
printf '# FAKE TEST DATA - not a real credential\ndb_user=demo\ndb_password=NOT-A-REAL-PASSWORD\n' |
  sudo tee /var/www/html/backup/config.bak >/dev/null

if ! sudo test -s /etc/apache2/likh4ry/weak.crt; then
  log "Creating a weak self-signed certificate (1024-bit, on purpose)"
  sudo openssl req -x509 -newkey rsa:1024 -sha1 -nodes -days 30 -subj "/CN=$(hostname)" \
    -keyout /etc/apache2/likh4ry/weak.key -out /etc/apache2/likh4ry/weak.crt 2>/dev/null
  sudo chmod 600 /etc/apache2/likh4ry/weak.key
fi

printf 'Listen %s:80\nListen %s:443\n' "$LAB_IP" "$LAB_IP" | sudo tee /etc/apache2/ports.conf >/dev/null
sudo tee /etc/apache2/sites-available/likh4ry.conf >/dev/null <<EOF
<VirtualHost $LAB_IP:80>
    DocumentRoot /var/www/html
</VirtualHost>
<VirtualHost $LAB_IP:443>
    DocumentRoot /var/www/html
    SSLEngine on
    SSLCipherSuite "ALL:@SECLEVEL=0"
    SSLProtocol -all +TLSv1 +TLSv1.1 +TLSv1.2
    SSLCertificateFile /etc/apache2/likh4ry/weak.crt
    SSLCertificateKeyFile /etc/apache2/likh4ry/weak.key
</VirtualHost>
<Directory /var/www/html/backup>
    Options +Indexes
</Directory>
EOF
# Named zz- so it is read after Ubuntu's security.conf.
sudo tee /etc/apache2/conf-available/zz-likh4ry-weak.conf >/dev/null <<'EOF'
ServerTokens Full
ServerSignature On
TraceEnable On
EOF
sudo a2enmod -q ssl >/dev/null
sudo a2dissite -q 000-default >/dev/null 2>&1 || true
sudo a2ensite -q likh4ry >/dev/null
sudo a2enconf -q zz-likh4ry-weak >/dev/null
sudo apache2ctl configtest
sudo systemctl enable apache2
sudo systemctl restart apache2

# ---------- FTP: anonymous, read-only, cleartext ----------
sudo mkdir -p /srv/ftp/pub
echo 'FAKE TEST FILE - lab use only' | sudo tee /srv/ftp/pub/readme.txt >/dev/null
sudo test -f /etc/vsftpd.conf.orig || sudo cp -p /etc/vsftpd.conf /etc/vsftpd.conf.orig
sudo tee /etc/vsftpd.conf >/dev/null <<EOF
listen=YES
listen_ipv6=NO
listen_address=$LAB_IP
anonymous_enable=YES
local_enable=NO
write_enable=NO
anon_upload_enable=NO
anon_mkdir_write_enable=NO
anon_root=/srv/ftp
xferlog_enable=YES
secure_chroot_dir=/var/run/vsftpd/empty
pam_service_name=vsftpd
EOF
sudo systemctl enable vsftpd
sudo systemctl restart vsftpd

# ---------- SSH: weak algorithms added (key-only login stays unchanged) ----------
weak_ssh=/etc/ssh/sshd_config.d/10-likh4ry-weak.conf
sudo tee "$weak_ssh" >/dev/null <<'EOF'
# Intentionally weak, for OpenVAS to find. Password login is not enabled here.
KexAlgorithms +diffie-hellman-group1-sha1,diffie-hellman-group14-sha1
Ciphers +3des-cbc,aes128-cbc
MACs +hmac-md5,hmac-sha1-96
EOF
sudo sshd -t || { sudo rm -f "$weak_ssh"; die "sshd rejected the weak settings; they were removed."; }
sudo systemctl restart ssh

# ---------- old web server in a container ----------
# Default configuration: the version is old and detectable, but the file-read and
# remote-code paths of CVE-2021-41773 are not opened.
sudo systemctl enable --now docker
if ! sudo docker inspect "$CONTAINER" >/dev/null 2>&1; then
  log "Starting $OLD_HTTPD_IMAGE on port 8080"
  retry 3 20 sudo docker pull "$OLD_HTTPD_IMAGE" || die "Could not pull $OLD_HTTPD_IMAGE. Is NAT still on?"
  sudo docker run -d --name "$CONTAINER" --restart unless-stopped -p "$LAB_IP:8080:80" \
    "$OLD_HTTPD_IMAGE" >/dev/null
else
  sudo docker start "$CONTAINER" >/dev/null
fi

# ========== FIM and log collection ==========
log "Configuring file integrity monitoring and log collection"
new_conf=$(mktemp)
# Drop our previous block, then add a fresh one.
sudo sed '/<!-- likh4ry-begin -->/,/<!-- likh4ry-end -->/d' "$CONF" >"$new_conf"
{
  echo '<!-- likh4ry-begin -->'
  echo '<ossec_config>'
  echo '  <syscheck>'
  echo '    <directories realtime="yes" check_all="yes" report_changes="yes">/var/www/html</directories>'
  # No report_changes here: it would copy private host keys into alerts.
  echo '    <directories realtime="yes" check_all="yes">/etc/ssh</directories>'
  echo '  </syscheck>'
  # Failed SSH logins are read from the journal or auth.log; add one only if neither is set.
  if ! grep -qE '<log_format>journald</log_format>|<location>/var/log/auth\.log</location>' "$new_conf"; then
    echo '  <localfile><log_format>syslog</log_format><location>/var/log/auth.log</location></localfile>'
  fi
  for f in /var/log/apache2/access.log /var/log/apache2/error.log; do
    grep -qF "<location>$f</location>" "$new_conf" ||
      echo "  <localfile><log_format>apache</log_format><location>$f</location></localfile>"
  done
  echo '</ossec_config>'
  echo '<!-- likh4ry-end -->'
} >>"$new_conf"

sudo test -f "$CONF.orig" || sudo cp -p "$CONF" "$CONF.orig"
old_conf=$(mktemp)
sudo cat "$CONF" >"$old_conf"
sudo install -o root -g wazuh -m 660 "$new_conf" "$CONF"
if ! sudo /var/ossec/bin/wazuh-syscheckd -t || ! sudo /var/ossec/bin/wazuh-logcollector -t; then
  sudo install -o root -g wazuh -m 660 "$old_conf" "$CONF"
  die "The agent rejected the new configuration; the previous one was restored."
fi
rm -f "$new_conf" "$old_conf"

sudo systemctl daemon-reload
sudo systemctl enable wazuh-agent
sudo systemctl restart wazuh-agent

# ========== checks ==========
log "Checking"
connected() { sudo grep -q "status='connected'" /var/ossec/var/run/wazuh-agentd.state 2>/dev/null; }
retry 30 5 connected || die "Agent is not connected. See: sudo tail -50 /var/ossec/logs/ossec.log"
retry 6 5 curl -fsS -o /dev/null "http://$LAB_IP/"       || die "No web server on port 80."
retry 6 5 curl -fksS -o /dev/null "https://$LAB_IP/"     || die "No web server on port 443."
retry 6 5 curl -fsS -o /dev/null "http://$LAB_IP:8080/"  || die "No old web server on port 8080."
retry 6 5 curl -fsS -o /dev/null "ftp://$LAB_IP/pub/readme.txt" || die "Anonymous FTP is not working."
sudo ss -ltnp | grep -E ':(21|22|80|443|8080) '

cat <<EOF

Agent $(hostname) is connected to $MANAGER_IP (group $AGENT_GROUP).
Vulnerable services on $LAB_IP: FTP 21, SSH 22, HTTP 80, HTTPS 443, old Apache 8080.

Now turn NAT off (run on the Ubuntu HOST), BEFORE scanning:
  VBoxManage controlvm pup-target-web acpipowerbutton
  # wait until it is powered off, then:
  VBoxManage modifyvm pup-target-web --nic1 none
  VBoxManage startvm pup-target-web --type headless
  VBoxManage snapshot pup-target-web take 02-target-ready

Test the alerts (then look in the Wazuh dashboard):
  Failed logins, from the host:
    for i in {1..8}; do ssh -o BatchMode=yes baduser@$LAB_IP true; done
  File integrity, on this VM:
    echo test | sudo tee /var/www/html/fim-test.txt && sleep 10 && sudo rm /var/www/html/fim-test.txt
EOF
