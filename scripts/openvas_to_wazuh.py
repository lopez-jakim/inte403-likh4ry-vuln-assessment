#!/usr/bin/env python3
"""Convert an exported OpenVAS (Greenbone) report to JSON lines that Wazuh can read (INT-02).

Input : a CSV or XML report exported from the Greenbone web interface.
Output: one JSON object per finding, for example
  {"integration": "openvas", "target_host": "192.168.56.30", "target_port": "21",
   "vuln_severity": "Medium", "vuln_cvss": 6.4, "vuln_cve": "CVE-1999-0497", ...}

Field names are prefixed on purpose: Wazuh's index template already defines data.port as an
object, so a plain "port" field makes the indexer reject the alert (HTTP 400).

Where the lines go (pick one):
  (default)           standard output
  --output FILE       append to FILE; use this when running on wazuh-srv (needs root for /var/log)
  --remote USER@HOST  append over SSH to FILE on that host (key or ssh-agent login only;
                      no password is read or stored here)

Findings already in the destination (same vuln_result_id) are skipped, so running it twice
does not create duplicate alerts. Severity is derived from the CVSS score:
Critical >= 9.0, High >= 7.0, Medium >= 4.0, Low > 0, Log = 0 (Log findings are skipped
unless --include-log is given).
"""
import argparse
import csv
import json
import re
import shlex
import subprocess
import sys
import xml.etree.ElementTree as ET

DEFAULT_PATH = "/var/log/openvas-findings.json"
SOLUTION_MAX = 500


def severity_for(cvss):
    if cvss >= 9.0:
        return "Critical"
    if cvss >= 7.0:
        return "High"
    if cvss >= 4.0:
        return "Medium"
    if cvss > 0:
        return "Low"
    return "Log"


def to_float(value):
    try:
        return round(float(str(value).strip()), 1)
    except ValueError:
        return 0.0


def clean(text, limit=None):
    text = re.sub(r"\s+", " ", text or "").strip()
    return text[:limit] if limit else text


def finding(host, port, cvss, cve, name, solution, result_id, oid, scan_time):
    cvss = to_float(cvss)
    return {
        "integration": "openvas",
        "target_host": clean(host),
        "target_port": clean(port) or "general",
        "vuln_severity": severity_for(cvss),
        "vuln_cvss": cvss,
        "vuln_cvss_text": f"{cvss:.1f}",   # Wazuh prints numbers as 6.400000; this is for alert text
        "vuln_cve": clean(cve).replace(", ", ",") or "none",
        "vuln_name": clean(name),
        "vuln_solution": clean(solution, SOLUTION_MAX),
        "vuln_result_id": clean(result_id),
        "vuln_oid": clean(oid),
        "vuln_scan_time": clean(scan_time),
    }


def read_csv(path):
    with open(path, encoding="utf-8-sig", newline="") as fh:
        for row in csv.DictReader(fh):
            yield finding(row.get("IP"), row.get("Port"), row.get("CVSS"), row.get("CVEs"),
                          row.get("NVT Name"), row.get("Solution"), row.get("Result ID"),
                          row.get("NVT OID"), row.get("Timestamp"))


def read_xml(path):
    for result in ET.parse(path).getroot().iter("result"):
        nvt = result.find("nvt")
        if nvt is None:
            continue
        host = result.findtext("host") or ""
        port = (result.findtext("port") or "").split("/")[0]
        if not port[:1].isdigit():
            port = ""
        cves = [r.get("id", "") for r in nvt.iter("ref") if r.get("type") == "cve"]
        legacy = nvt.findtext("cve") or ""
        if not cves and legacy.upper().startswith("CVE-"):
            cves = [c.strip() for c in legacy.split(",")]
        cvss = result.findtext("severity") or nvt.findtext("cvss_base") or "0"
        yield finding(host, port, cvss, ",".join(cves), nvt.findtext("name"),
                      nvt.findtext("solution"), result.get("id"), nvt.get("oid"),
                      result.findtext("creation_time"))


def read_report(path):
    with open(path, encoding="utf-8-sig") as fh:
        first = fh.read(1)
    return read_xml(path) if first == "<" else read_csv(path)


def ssh_cmd(remote, command):
    return ["ssh", "-o", "BatchMode=yes", "-o", "ConnectTimeout=10", remote, command]


def existing_ids(args):
    """result_id values already present at the destination."""
    if args.remote:
        proc = subprocess.run(ssh_cmd(args.remote, "sudo cat " + shlex.quote(args.path)),
                              capture_output=True, text=True)
        if proc.returncode != 0:
            sys.exit(f"Cannot read {args.path} on {args.remote}: {proc.stderr.strip()}\n"
                     "Run scripts/04_setup_integration.sh on wazuh-srv first.")
        lines = proc.stdout.splitlines()
    elif args.output:
        try:
            with open(args.output, encoding="utf-8") as fh:
                lines = fh.read().splitlines()
        except FileNotFoundError:
            lines = []
    else:
        return set()
    ids = set()
    for line in lines:
        try:
            ids.add(json.loads(line).get("vuln_result_id"))
        except (ValueError, AttributeError):
            pass
    return ids


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("report", help="exported OpenVAS report (.csv or .xml)")
    ap.add_argument("--output", metavar="FILE", help=f"append to FILE (for example {DEFAULT_PATH})")
    ap.add_argument("--remote", metavar="USER@HOST", help="append over SSH instead (key login)")
    ap.add_argument("--path", default=DEFAULT_PATH, help=f"file on the remote host (default {DEFAULT_PATH})")
    ap.add_argument("--include-log", action="store_true", help="keep informational (CVSS 0) findings")
    args = ap.parse_args()
    if args.output and args.remote:
        ap.error("use either --output or --remote, not both")

    seen = existing_ids(args)
    lines, skipped = [], 0
    for item in read_report(args.report):
        if item["vuln_severity"] == "Log" and not args.include_log:
            continue
        if item["vuln_result_id"] and item["vuln_result_id"] in seen:
            skipped += 1
            continue
        seen.add(item["vuln_result_id"])
        lines.append(json.dumps(item, ensure_ascii=True, separators=(", ", ": ")))
    payload = "".join(line + "\n" for line in lines)

    if args.remote:
        if payload:
            proc = subprocess.run(
                ssh_cmd(args.remote, "sudo tee -a " + shlex.quote(args.path) + " >/dev/null"),
                input=payload, text=True, capture_output=True)
            if proc.returncode != 0:
                sys.exit(f"Could not write to {args.remote}: {proc.stderr.strip()}")
    elif args.output:
        try:
            with open(args.output, "a", encoding="utf-8") as fh:
                fh.write(payload)
        except PermissionError:
            sys.exit(f"No permission for {args.output}. Run with sudo.")
    else:
        sys.stdout.write(payload)

    dest = args.remote or args.output or "stdout"
    print(f"{len(lines)} finding(s) written to {dest}, {skipped} already present", file=sys.stderr)


if __name__ == "__main__":
    main()
