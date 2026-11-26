#!/usr/bin/env bash
# COMMENT 3 (-1): "What about Nmap scans of UDP ports?"
# Adds UDP coverage to SEC-01. Run on CMU VPN. Needs sudo for -sU.
set -uo pipefail
source "$(dirname "$0")/00-config.sh"
OUT="$EVID/sec01-udp-$(ts)"
echo "[*] UDP top-100 service scan (slow; -sU is rate-limited by design)"
sudo nmap -sU -sV --top-ports 100 --open -oN "${OUT}.nmap" -oX "${OUT}.xml" "$TARGET_IP" | tee "${OUT}.stdout"
echo "[*] Targeted common UDP services (DNS/NTP/SNMP/mDNS/SSDP/IKE/syslog)"
sudo nmap -sU -sV -p 53,67,68,69,123,137,138,161,500,514,1900,4500,5353 --open -oN "${OUT}-common.nmap" "$TARGET_IP" | tee -a "${OUT}.stdout"
echo
echo "[+] Saved: ${OUT}.nmap / .xml / .stdout"
echo "[>] Record in the report (5.7 SEC-01): list any open|open/filtered UDP ports, or state"
echo "    'no additional UDP-exposed services were found' if all are closed/filtered."
