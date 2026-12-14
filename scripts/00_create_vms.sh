#!/usr/bin/env bash
# Likh4ry lab: create the three lab VMs in VirtualBox. Run on the Ubuntu host as your normal user.
# Safe to re-run: finished VMs (with the 01-base-clean snapshot) are skipped.
set -euo pipefail

VM_USER=${VM_USER:-likh4ry}
SSH_KEY=${SSH_KEY:-$HOME/.ssh/id_ed25519}
CACHE_DIR=${CACHE_DIR:-/tmp/likh4ry-cache}
IMAGE_URL=https://cloud-images.ubuntu.com/releases/noble/release
IMAGE=ubuntu-24.04-server-cloudimg-amd64.img
HOSTONLY_IF=vboxnet0
SNAPSHOT=01-base-clean
MARKER=likh4ry/managed
# name vcpu ram_MB disk_MB last_ip_octet
VMS=(
  "openvas-srv    4 6144 61440 10"
  "wazuh-srv      4 6144 51200 20"
  "pup-target-web 2 2048 25600 30"
)

CREATING=""     # name of a half-built VM, removed if the script fails

log()  { printf '\n==> %s\n' "$*"; }
die()  { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

cleanup() {
  [[ -n $CREATING ]] || return 0
  printf 'Removing half-built VM %s\n' "$CREATING" >&2
  VBoxManage unregistervm "$CREATING" --delete >/dev/null 2>&1 || true
  local dir="$MACHINE_DIR/$CREATING"
  rm -f "$dir/disk.vdi" "$dir/seed.iso" "$dir/console.log"
  rmdir "$dir" 2>/dev/null || true
}
trap cleanup EXIT

[[ $EUID -ne 0 ]] || die "Run as your normal user, not with sudo (the VMs would belong to root)."
command -v VBoxManage >/dev/null || die "VirtualBox is not installed."

# ---------- host tools ----------
missing=()
for pkg in cloud-image-utils qemu-utils genisoimage curl openssh-client; do
  dpkg -s "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
done
if ((${#missing[@]})); then
  log "Installing host packages: ${missing[*]}"
  sudo apt-get update
  sudo apt-get install -y "${missing[@]}"
fi

# ---------- SSH key ----------
if [[ ! -f $SSH_KEY ]]; then
  log "Creating SSH keypair $SSH_KEY (no passphrase, lab use)"
  mkdir -p "$(dirname "$SSH_KEY")"
  ssh-keygen -t ed25519 -N "" -f "$SSH_KEY"
fi
[[ -f $SSH_KEY.pub ]] || die "$SSH_KEY.pub is missing."
if ! ssh-keygen -y -P "" -f "$SSH_KEY" >/dev/null 2>&1; then
  ssh-add -L 2>/dev/null | grep -qF "$(awk '{print $2}' "$SSH_KEY.pub")" ||
    die "The key has a passphrase. Run: ssh-add $SSH_KEY"
fi
SSH_OPTS=(-i "$SSH_KEY" -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=accept-new)

# ---------- host-only network ----------
hostonly_ip() {
  VBoxManage list hostonlyifs |
    awk -v want="$HOSTONLY_IF" '$1=="Name:"{n=$2} $1=="IPAddress:" && n==want {print $2}'
}
if [[ -z $(hostonly_ip) ]]; then
  log "Creating host-only interface $HOSTONLY_IF"
  VBoxManage hostonlyif create
  [[ -n $(hostonly_ip) ]] || die "VirtualBox did not create $HOSTONLY_IF. Check 'VBoxManage list hostonlyifs'."
  VBoxManage hostonlyif ipconfig "$HOSTONLY_IF" --ip 192.168.56.1 --netmask 255.255.255.0
fi
[[ $(hostonly_ip) == 192.168.56.1 ]] ||
  die "$HOSTONLY_IF has address $(hostonly_ip), expected 192.168.56.1. Not changing an existing network."

# ---------- base image ----------
fetch_image() {
  mkdir -p "$CACHE_DIR"
  local sums
  sums=$(curl -fsSL "$IMAGE_URL/SHA256SUMS" | grep -E " \*?${IMAGE}\$") ||
    die "Could not get the checksum for $IMAGE."
  if [[ -f $CACHE_DIR/$IMAGE ]] && (cd "$CACHE_DIR" && sha256sum -c --status <<<"$sums"); then
    log "Using cached image $CACHE_DIR/$IMAGE"
    return
  fi
  log "Downloading $IMAGE"
  curl -fL --retry 3 -o "$CACHE_DIR/$IMAGE" "$IMAGE_URL/$IMAGE"
  (cd "$CACHE_DIR" && sha256sum -c <<<"$sums") || die "Checksum mismatch for $IMAGE."
}

# ---------- helpers ----------
MACHINE_DIR=$(VBoxManage list systemproperties | sed -n 's/^Default machine folder: *//p')
[[ -n $MACHINE_DIR ]] || die "Cannot find the VirtualBox machine folder."

vm_exists()    { VBoxManage showvminfo "$1" >/dev/null 2>&1; }
vm_state()     { VBoxManage showvminfo "$1" --machinereadable | sed -n 's/^VMState="\(.*\)"$/\1/p'; }
has_snapshot() {
  local list
  list=$(VBoxManage snapshot "$1" list --machinereadable 2>/dev/null) || return 1
  grep -q "=\"$SNAPSHOT\"" <<<"$list"
}

start_vm() {
  case $(vm_state "$1") in
    running) ;;
    paused)  VBoxManage controlvm "$1" resume ;;
    *)       VBoxManage startvm "$1" --type headless ||
               die "Could not start $1. If the error mentions VMX root mode, KVM is in use: sudo modprobe -r kvm_intel kvm" ;;
  esac
}

wait_ssh() {   # name ip
  local deadline=$((SECONDS + 600))
  log "Waiting for SSH on $1 ($2)"
  until ssh "${SSH_OPTS[@]}" "$VM_USER@$2" true 2>/dev/null; do
    ((SECONDS < deadline)) || die "No SSH on $1 after 10 minutes. See $MACHINE_DIR/$1/console.log"
    sleep 5
  done
}

build_vm() {   # name vcpu ram disk octet
  local name=$1 cpus=$2 ram=$3 disk=$4 octet=$5
  local ip=192.168.56.$octet dir="$MACHINE_DIR/$name"
  local natmac="08002756a0$octet" mgmtmac="08002756b0$octet"
  local colon='s/../&:/g; s/:$//'

  ! ping -c1 -W1 "$ip" >/dev/null 2>&1 || die "$ip is already in use."
  [[ ! -e $dir ]] || die "$dir exists but no VM named $name is registered. Inspect and remove it."
  fetch_image

  log "Creating $name"
  CREATING=$name
  VBoxManage createvm --name "$name" --ostype Ubuntu_64 --register >/dev/null
  VBoxManage setextradata "$name" "$MARKER" 1

  qemu-img convert -O vdi "$CACHE_DIR/$IMAGE" "$dir/disk.vdi"
  VBoxManage modifymedium disk "$dir/disk.vdi" --resize "$disk"

  cat >"$WORK/user-data" <<EOF
#cloud-config
hostname: $name
manage_etc_hosts: true
timezone: Asia/Manila
ssh_pwauth: false
users:
  - name: $VM_USER
    groups: [sudo]
    shell: /bin/bash
    sudo: "ALL=(ALL) NOPASSWD:ALL"
    lock_passwd: true
    ssh_authorized_keys:
      - $(cat "$SSH_KEY.pub")
EOF
  printf 'instance-id: likh4ry-%s\nlocal-hostname: %s\n' "$name" "$name" >"$WORK/meta-data"
  cat >"$WORK/network-config" <<EOF
version: 2
ethernets:
  nat0:
    match: {macaddress: "$(sed "$colon" <<<"$natmac")"}
    set-name: nat0
    dhcp4: true
    optional: true
  mgmt0:
    match: {macaddress: "$(sed "$colon" <<<"$mgmtmac")"}
    set-name: mgmt0
    addresses: [$ip/24]
EOF
  cloud-localds --network-config="$WORK/network-config" "$dir/seed.iso" "$WORK/user-data" "$WORK/meta-data"

  VBoxManage modifyvm "$name" \
    --cpus "$cpus" --memory "$ram" --ioapic on --rtc-use-utc on \
    --graphicscontroller vmsvga --vram 16 \
    --nic1 nat --mac-address1 "$natmac" \
    --nic2 hostonly --host-only-adapter2 "$HOSTONLY_IF" --mac-address2 "$mgmtmac" \
    --uart1 0x3F8 4 --uart-mode1 file "$dir/console.log"
  VBoxManage storagectl "$name" --name SATA --add sata --controller IntelAhci --portcount 2 --bootable on
  VBoxManage storageattach "$name" --storagectl SATA --port 0 --device 0 --type hdd --medium "$dir/disk.vdi"
  VBoxManage storageattach "$name" --storagectl SATA --port 1 --device 0 --type dvddrive --medium "$dir/seed.iso"
  CREATING=""

  ssh-keygen -R "$ip" >/dev/null 2>&1 || true   # forget the key of an older VM at this address
}

provision() {  # name vcpu ram disk octet
  local name=$1 ip=192.168.56.$5 rc=0 deadline

  if vm_exists "$name"; then
    [[ $(VBoxManage getextradata "$name" "$MARKER") == "Value: 1" ]] ||
      die "A VM named $name exists that this script did not create. Rename or remove it."
    if has_snapshot "$name"; then
      log "$name already provisioned (snapshot $SNAPSHOT), skipping"
      return
    fi
    log "$name exists without $SNAPSHOT, resuming"
  else
    build_vm "$@"
  fi

  start_vm "$name"
  wait_ssh "$name" "$ip"
  log "Waiting for cloud-init on $name"
  ssh "${SSH_OPTS[@]}" "$VM_USER@$ip" 'cloud-init status --wait' >/dev/null || rc=$?
  # exit code 2 means "done, with recoverable warnings"
  [[ $rc == 0 || $rc == 2 ]] || die "cloud-init failed on $name. Run: ssh $VM_USER@$ip sudo cloud-init status --long"

  # Snapshot powered off: smaller, and restores to a clean boot.
  log "Shutting down $name for the snapshot"
  ssh "${SSH_OPTS[@]}" "$VM_USER@$ip" 'sudo systemctl poweroff' >/dev/null 2>&1 || true
  deadline=$((SECONDS + 180))
  until [[ $(vm_state "$name") == poweroff ]]; do
    ((SECONDS < deadline)) || die "$name did not power off."
    sleep 3
  done
  sleep 3
  VBoxManage snapshot "$name" take "$SNAPSHOT" --description "Fresh Ubuntu 24.04, SSH key access"
}

WORK=$(mktemp -d)
trap 'cleanup; rm -rf "$WORK"' EXIT

for spec in "${VMS[@]}"; do
  read -r -a f <<<"$spec"
  provision "${f[@]}"
done

# VMs are built one at a time and left off to save RAM. Start the one needed next.
start_vm openvas-srv
wait_ssh openvas-srv 192.168.56.10

log "Done. openvas-srv is running; the other two are powered off."
cat <<EOF
  ssh $VM_USER@192.168.56.10                 # openvas-srv
  VBoxManage startvm wazuh-srv --type headless        # then ssh $VM_USER@192.168.56.20
  VBoxManage startvm pup-target-web --type headless   # then ssh $VM_USER@192.168.56.30

Next:
  scp scripts/01_deploy_openvas.sh $VM_USER@192.168.56.10:/tmp/
  ssh -t $VM_USER@192.168.56.10 'bash /tmp/01_deploy_openvas.sh'
EOF
