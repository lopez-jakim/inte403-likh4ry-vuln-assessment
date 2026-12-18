#!/usr/bin/env bash
# Likh4ry lab (INT-02/INT-03): let Wazuh read OpenVAS findings and raise alerts.
# Run INSIDE wazuh-srv as your normal user, after 02_deploy_wazuh.sh. Safe to re-run.
#   --reset-findings   also back up and empty the findings file, so a report can be ingested again
#
# Adds, without touching rules 100100-100102:
#   - /var/log/openvas-findings.json            (written by scripts/openvas_to_wazuh.py)
#   - a <localfile> block in /var/ossec/etc/ossec.conf (log_format json)
#   - rules 100110-100113 in /var/ossec/etc/rules/likh4ry_openvas_rules.xml
set -euo pipefail

FINDINGS=${FINDINGS_FILE:-/var/log/openvas-findings.json}
CONF=/var/ossec/etc/ossec.conf
RULES=/var/ossec/etc/rules/likh4ry_openvas_rules.xml

log() { printf '\n==> %s\n' "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

reset=0
case "${1:-}" in
  "") ;;
  --reset-findings) reset=1 ;;
  *) printf 'Usage: %s [--reset-findings]\n' "$0" >&2; exit 2 ;;
esac

[[ $EUID -ne 0 ]] || die "Run as your normal user; the script uses sudo where needed."
[[ $(hostname) == wazuh-srv ]] || die "This must run inside wazuh-srv, not on $(hostname)."
sudo test -x /var/ossec/bin/wazuh-analysisd || die "Wazuh is not installed. Run 02_deploy_wazuh.sh first."

if ((reset)) && sudo test -s "$FINDINGS"; then
  backup="$FINDINGS.bak-$(date +%Y%m%d-%H%M%S)"
  log "Backing up the findings file to $backup"
  sudo cp -p "$FINDINGS" "$backup"
  sudo truncate -s 0 "$FINDINGS"
fi

# The file must exist BEFORE Wazuh starts watching it: logcollector skips what a new file already holds.
sudo touch "$FINDINGS"
sudo chown root:root "$FINDINGS"
sudo chmod 640 "$FINDINGS"

# ---------- rules ----------
# The base rule fires for every OpenVAS line; one child rule per severity band then raises the level.
new_rules=$(mktemp)
cat >"$new_rules" <<'EOF'
<group name="local,likh4ry,openvas,">
  <!-- Base: any JSON line written by openvas_to_wazuh.py -->
  <rule id="100110" level="5">
    <decoded_as>json</decoded_as>
    <field name="integration">^openvas$</field>
    <description>OpenVAS finding on $(target_host):$(target_port): $(vuln_name) (CVSS $(vuln_cvss_text), CVE: $(vuln_cve))</description>
    <group>vulnerability,openvas,</group>
  </rule>

  <rule id="100111" level="7">
    <if_sid>100110</if_sid>
    <field name="vuln_severity">^Low$|^Medium$</field>
    <description>OpenVAS Low/Medium finding on $(target_host):$(target_port): $(vuln_name) (CVSS $(vuln_cvss_text), CVE: $(vuln_cve))</description>
    <group>vulnerability,openvas,</group>
  </rule>

  <rule id="100112" level="10">
    <if_sid>100110</if_sid>
    <field name="vuln_severity">^High$</field>
    <description>OpenVAS HIGH finding on $(target_host):$(target_port): $(vuln_name) (CVSS $(vuln_cvss_text), CVE: $(vuln_cve))</description>
    <group>vulnerability,openvas,</group>
  </rule>

  <rule id="100113" level="12">
    <if_sid>100110</if_sid>
    <field name="vuln_severity">^Critical$</field>
    <description>OpenVAS CRITICAL finding on $(target_host):$(target_port): $(vuln_name) (CVSS $(vuln_cvss_text), CVE: $(vuln_cve))</description>
    <group>vulnerability,openvas,</group>
  </rule>
</group>
EOF

# ---------- ossec.conf block ----------
new_conf=$(mktemp)
sudo sed '/<!-- likh4ry-openvas-begin -->/,/<!-- likh4ry-openvas-end -->/d' "$CONF" >"$new_conf"
cat >>"$new_conf" <<EOF
<!-- likh4ry-openvas-begin -->
<ossec_config>
  <localfile>
    <log_format>json</log_format>
    <location>$FINDINGS</location>
  </localfile>
</ossec_config>
<!-- likh4ry-openvas-end -->
EOF

changed=0
if ! sudo cmp -s "$new_rules" "$RULES" || ! sudo cmp -s "$new_conf" "$CONF"; then
  changed=1
  log "Installing the rules and the log source"
  old_rules=$(mktemp); old_conf=$(mktemp); had_rules=0
  if sudo test -f "$RULES"; then sudo cat "$RULES" >"$old_rules"; had_rules=1; fi
  sudo cat "$CONF" >"$old_conf"
  sudo install -o wazuh -g wazuh -m 660 "$new_rules" "$RULES"
  sudo install -o root -g wazuh -m 660 "$new_conf" "$CONF"
  if ! sudo /var/ossec/bin/wazuh-analysisd -t; then
    if ((had_rules)); then sudo install -o wazuh -g wazuh -m 660 "$old_rules" "$RULES"
    else sudo rm -f "$RULES"; fi
    sudo install -o root -g wazuh -m 660 "$old_conf" "$CONF"
    die "Wazuh rejected the rules or configuration; the previous files were restored."
  fi
  rm -f "$old_rules" "$old_conf"
fi
rm -f "$new_rules" "$new_conf"

if ((changed)) || ((reset)) || ! sudo systemctl is-active --quiet wazuh-manager; then
  sudo systemctl restart wazuh-manager
fi
for _ in {1..30}; do sudo systemctl is-active --quiet wazuh-manager && break; sleep 2; done
sudo systemctl is-active --quiet wazuh-manager || die "wazuh-manager did not start: sudo journalctl -u wazuh-manager"

cat <<EOF

Ready. Wazuh now reads $FINDINGS and alerts with rules 100110-100113.

Ingest a report from the Ubuntu host (key login as likh4ry, no password):
  python3 scripts/openvas_to_wazuh.py REPORT.csv --remote likh4ry@192.168.56.20

Watch the alerts on wazuh-srv:
  sudo tail -f /var/ossec/logs/alerts/alerts.json | grep --line-buffered '"integration":"openvas"'
EOF
