#!/usr/bin/env bash
# Likh4ry lab: safely power down and export the three VirtualBox VMs as OVF 2.0 (.ova) appliances.
# Run on the Ubuntu host as your normal user.
set -euo pipefail

EXPORT_DIR=${EXPORT_DIR:-./ova-exports}
SHUTDOWN_TIMEOUT=${SHUTDOWN_TIMEOUT:-120}
VMS=(
  "openvas-srv"
  "wazuh-srv"
  "pup-target-web"
)

log() { printf '\n==> %s\n' "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

command -v VBoxManage >/dev/null || die "VirtualBox (VBoxManage) is not installed."

vm_state() {
  VBoxManage showvminfo "$1" --machinereadable | sed -n 's/^VMState="\(.*\)"$/\1/p'
}

poweroff_vm() {
  local vm=$1
  local state
  state=$(vm_state "$vm")

  case "$state" in
    poweroff)
      log "$vm is already powered off."
      return 0
      ;;
    paused)
      log "Resuming paused VM $vm before graceful shutdown..."
      VBoxManage controlvm "$vm" resume
      ;;
    saved)
      log "Discarding saved state or starting $vm? Please power off $vm cleanly before exporting."
      die "$vm is in 'saved' state. Start it and shut it down cleanly first."
      ;;
  esac

  log "Sending ACPI shutdown signal to $vm..."
  VBoxManage controlvm "$vm" acpipowerbutton

  local elapsed=0
  while [[ $(vm_state "$vm") != "poweroff" ]]; do
    if ((elapsed >= SHUTDOWN_TIMEOUT)); then
      die "Timed out waiting for $vm to power off after ${SHUTDOWN_TIMEOUT}s."
    fi
    sleep 3
    elapsed=$((elapsed + 3))
  done
  log "$vm powered off cleanly."
}

mkdir -p "$EXPORT_DIR"

for vm in "${VMS[@]}"; do
  VBoxManage showvminfo "$vm" >/dev/null 2>&1 || die "VM '$vm' was not found in VirtualBox."
  poweroff_vm "$vm"
done

for vm in "${VMS[@]}"; do
  out="$EXPORT_DIR/$vm.ova"
  if [[ -f "$out" ]]; then
    log "Removing previous export: $out"
    rm -f "$out"
  fi
  log "Exporting $vm to $out (OVF 2.0)..."
  VBoxManage export "$vm" -o "$out" --ovf20
done

cat <<EOF

==> Export complete!
Files created in $EXPORT_DIR:
  - $EXPORT_DIR/openvas-srv.ova
  - $EXPORT_DIR/wazuh-srv.ova
  - $EXPORT_DIR/pup-target-web.ova

NEXT STEP:
  Upload these .ova files to Team Likh4ry's shared Google Drive so teammates can
  import them without running manual installation commands.
  (Do NOT commit .ova files to Git — they are excluded by .gitignore.)
EOF
