#!/usr/bin/env bash
# Runs the three re-tests THROUGH your OpenClaw agents on the CMU gateway, per the
# report's AI-agent methodology, with model fallback: astra -> opus -> sonnet-5.5.
# Each test is dispatched as one small "execute now, do not narrate" task. The agent
# runs the matching retests/*.sh and the raw evidence lands in evidence/retests/.
# Adjust MODEL_* to the exact gateway IDs printed by: openclaw models (or /models).
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/00-config.sh"
MODELS=("${MODEL_PRIMARY:-cmu-gateway/astra}" "${MODEL_FB1:-cmu-gateway/opus}" "${MODEL_FB2:-cmu-gateway/sonnet-5.5}")
RUNLOG="$EVID/openclaw-run-$(ts).log"; : > "$RUNLOG"

dispatch(){ # name  prompt
  local name="$1" prompt="$2" m rc
  for m in "${MODELS[@]}"; do
    echo "[openclaw] $name via $m" | tee -a "$RUNLOG"
    # retry once on transient 500/connection reset, per the engagement's standing rule
    for attempt in 1 2; do
      if openclaw run --model "$m" --message "$prompt" >>"$RUNLOG" 2>&1; then
        echo "[openclaw] $name OK on $m" | tee -a "$RUNLOG"; return 0
      fi
      rc=$?; echo "[openclaw] $name attempt $attempt failed on $m (rc=$rc)" | tee -a "$RUNLOG"; sleep 3
    done
  done
  echo "[openclaw] $name FAILED on all models — run retests/$name.sh directly" | tee -a "$RUNLOG"; return 1
}

P_UDP="Execute now, do not narrate a plan. Run the script $HERE/retest-udp.sh to completion and then reply with only the open UDP ports it reported (or 'none')."
P_UP="Execute now, do not narrate a plan. Run $HERE/retest-upload.sh to completion, then reply with only the http status returned for each of: benign, exe, webshell, malformed."
P_WD="Execute now, do not narrate a plan. Run $HERE/retest-write-delete.sh to completion, then reply with only the http status of each create/modify/delete step."

dispatch retest-udp          "$P_UDP"
dispatch retest-upload       "$P_UP"
dispatch retest-write-delete "$P_WD"
echo "[done] log: $RUNLOG ; evidence under $EVID"
