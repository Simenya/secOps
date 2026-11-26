#!/usr/bin/env bash
# One-shot: run all three professor re-tests, collect evidence, and bundle the current
# report + evidence + logs into a single zip. Run on Kali, on the CMU VPN.
#   ./run-all.sh            # direct run
#   ./run-all.sh --openclaw # dispatch through OpenClaw agents (astra->opus->sonnet-5.5)
set -uo pipefail
REPO="$(cd "$(dirname "$0")" && pwd)"; cd "$REPO"
MODE="${1:-direct}"
export TARGET_IP="${TARGET_IP:-172.29.108.118}"
export EVID="$REPO/evidence/retests"
TS="$(date -u +%Y%m%dT%H%M%SZ)"
LOG="$EVID/run-all-$TS.log"; mkdir -p "$EVID"; : > "$LOG"
echo "[run-all] mode=$MODE target=$TARGET_IP  $TS" | tee -a "$LOG"

# key once, shared by all sub-scripts
if [[ -z "${APIKEY:-}" && -f "$HOME/.config/secops/apikey" ]]; then export APIKEY="$(cat "$HOME/.config/secops/apikey")"; fi
if [[ -z "${APIKEY:-}" ]]; then read -rsp "Public X-API-Key: " APIKEY; echo; export APIKEY; fi

run(){ echo "[run-all] >>> $*" | tee -a "$LOG"; "$@" 2>&1 | tee -a "$LOG"; }

if [[ "$MODE" == "--openclaw" ]]; then
  run ./retests/retest-openclaw.sh || echo "[run-all] openclaw path had failures; see log" | tee -a "$LOG"
else
  run ./retests/retest-udp.sh          || echo "[run-all] udp test non-zero (check sudo/VPN)" | tee -a "$LOG"
  run ./retests/retest-upload.sh       || echo "[run-all] upload test non-zero" | tee -a "$LOG"
  run ./retests/retest-write-delete.sh || echo "[run-all] write-delete test non-zero" | tee -a "$LOG"
fi

# pick the newest report docx (relative path for a clean archive)
REPORT_REL="$(cd "$REPO" && ls -t report/*.docx 2>/dev/null | head -1)"
OUT="$REPO/deliverable"; mkdir -p "$OUT"
ZIP="$OUT/secops-retest-bundle-$TS.zip"
echo "[run-all] bundling -> $ZIP" | tee -a "$LOG"
cat > "$EVID/MANIFEST-$TS.txt" <<MAN
SecOps re-test bundle $TS
report:   $REPORT_REL
evidence: $(find "$EVID" -type f | wc -l) files
mode:     $MODE
MAN
( cd "$REPO" && zip -rq "$ZIP" \
    "$REPORT_REL" \
    evidence/retests \
    retests \
    HANDOFF.md 2>/dev/null ) || true
REPORT="$REPO/$REPORT_REL"
echo
echo "[run-all] DONE"
echo "  bundle : $ZIP"
echo "  report : $REPORT"
echo "  evidence: $EVID"
echo "  log    : $LOG"
echo "[next] send the bundle back to finalize the three findings."
