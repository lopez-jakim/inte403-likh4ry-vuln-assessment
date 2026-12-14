#!/usr/bin/env bash
# Likh4ry lab: deploy Greenbone Community Containers. Run INSIDE openvas-srv as your normal user.
# Safe to re-run.
# Sources: https://greenbone.github.io/docs/latest/22.4/container/
#          https://docs.docker.com/engine/install/ubuntu/
set -euo pipefail

MGMT_IP=${MGMT_IP:-192.168.56.10}
DIR=${DOWNLOAD_DIR:-$HOME/greenbone-community-edition}
COMPOSE_URL=https://greenbone.github.io/docs/latest/_static/compose.yaml
PASS_FILE=$DIR/.admin-password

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

[[ $EUID -ne 0 ]] || die "Run as your normal user; the script uses sudo where needed."
[[ $(hostname) == openvas-srv ]] || die "This must run inside openvas-srv, not on $(hostname)."
ip -4 -o addr show | grep -qF " $MGMT_IP/" || die "$MGMT_IP is not configured on this machine."
cloud-init status --wait >/dev/null 2>&1 || true

# ---------- Docker Engine + Compose ----------
if ! sudo docker compose version >/dev/null 2>&1; then
  log "Installing Docker Engine from Docker's apt repository"
  sudo apt-get update
  sudo apt-get install -y ca-certificates curl
  sudo install -m 0755 -d /etc/apt/keyrings
  sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
  sudo chmod a+r /etc/apt/keyrings/docker.asc
  sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
  sudo apt-get update
  sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
fi
sudo systemctl enable --now docker
id -nG "$USER" | grep -qw docker || sudo usermod -aG docker "$USER"   # applies at next login

# ---------- compose file ----------
mkdir -p "$DIR"
if [[ ! -s $DIR/compose.yaml.orig || ${REFRESH_COMPOSE:-0} == 1 ]]; then
  log "Downloading the official compose file"
  curl -fsSL --retry 3 -o "$DIR/compose.yaml.part" "$COMPOSE_URL"
  mv "$DIR/compose.yaml.part" "$DIR/compose.yaml.orig"
fi

# The official file publishes the web UI on 127.0.0.1 only. Move it to the
# management address (not 0.0.0.0, so it is not exposed on the NAT adapter).
log "Binding the web UI to $MGMT_IP"
sed -e "s/- 127\.0\.0\.1:443:443/- $MGMT_IP:443:443/" \
    -e "s/- 127\.0\.0\.1:9392:9392/- $MGMT_IP:9392:9392/" \
    -e "s|^\( *\)ENABLE_TLS_GENERATION: true|&\n\1NGINX_HOST: \"$MGMT_IP\"\n\1NGINX_ACCESS_CONTROL_ALLOW_ORIGIN_HEADER: \"https://$MGMT_IP\"|" \
    "$DIR/compose.yaml.orig" >"$DIR/compose.yaml.part"
for expected in "- $MGMT_IP:443:443" "- $MGMT_IP:9392:9392" "NGINX_HOST: \"$MGMT_IP\""; do
  grep -qF -- "$expected" "$DIR/compose.yaml.part" ||
    die "The official compose file changed: could not apply '$expected'. Edit this script after reading $DIR/compose.yaml.orig"
done
mv "$DIR/compose.yaml.part" "$DIR/compose.yaml"

DC=(sudo docker compose -f "$DIR/compose.yaml")

# ---------- pull and start ----------
free_gb=$(df --output=avail -BG / | tail -1 | tr -dc 0-9)
((free_gb >= 20)) || log "WARNING: only ${free_gb} GB free on /"

log "Pulling images and feed data (several GB, can take a long time)"
retry 3 30 "${DC[@]}" pull </dev/null || die "Image pull failed. Check the network and re-run."
log "Starting containers"
retry 3 60 "${DC[@]}" up -d </dev/null || die "Start failed. See: ${DC[*]} logs"

# ---------- admin password ----------
# The stack creates admin/admin by default, so replace it straight away.
if [[ ! -s $PASS_FILE ]]; then
  log "Setting a random admin password (waits for gvmd to be ready)"
  password=$(openssl rand -base64 24 | tr -d '/+=')
  set_password() {
    "${DC[@]}" exec -T -u gvmd gvmd gvmd --user=admin --new-password="$password" </dev/null >/dev/null 2>&1
  }
  retry 90 20 set_password ||
    die "Could not set the password. The default admin/admin may still work: check '${DC[*]} logs gvmd' and re-run."
  (umask 077; printf '%s\n' "$password" >"$PASS_FILE")
fi

# ---------- check ----------
web_up() { [[ $(curl -ks -o /dev/null -w '%{http_code}' "https://$MGMT_IP/") == 200 ]]; }
retry 30 10 web_up || die "No web UI at https://$MGMT_IP/. See: ${DC[*]} logs nginx"

"${DC[@]}" ps </dev/null
cat <<EOF

Web UI:   https://$MGMT_IP/   (self-signed certificate)
User:     admin
Password: stored in $PASS_FILE   (view with: cat $PASS_FILE)

The feed sync is now loading in the background and can take hours.
Do not scan until Administration > Feed Status shows every feed as Current.
Follow progress:
  sudo docker compose -f $DIR/compose.yaml logs -f ospd-openvas gvmd
Look for:  "Finished loading VTs", "Updating SCAP info succeeded", "Updating CERT info succeeded"

When the feeds are Current, take a snapshot from the host:
  VBoxManage snapshot openvas-srv take 02-openvas-synced
EOF
