#!/usr/bin/env bash
# Shared config for the three professor re-tests. Source this, don't run it.
# Run everything on the Kali machine WHILE CONNECTED TO THE CMU VPN.
export TARGET_IP="${TARGET_IP:-172.29.108.118}"
export BACKEND="http://${TARGET_IP}:8001"
export QDRANT="http://${TARGET_IP}:6333"
export EVID="${EVID:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/evidence/retests}"
mkdir -p "$EVID"
# Public API key (already leaked per SEC-02). Prefer env/secret file over hardcoding.
if [[ -z "${APIKEY:-}" && -f "$HOME/.config/secops/apikey" ]]; then APIKEY="$(cat "$HOME/.config/secops/apikey")"; fi
if [[ -z "${APIKEY:-}" ]]; then read -rsp "Public X-API-Key: " APIKEY; echo; fi
export APIKEY
ts(){ date -u +%Y%m%dT%H%M%SZ; }
echo "[cfg] TARGET=$TARGET_IP  EVID=$EVID"
