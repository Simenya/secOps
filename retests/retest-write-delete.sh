#!/usr/bin/env bash
# COMMENT 5 (-1): "Did you confirm you could actually modify or delete documents via
# POST, PUT or DELETE?" We prove the write/modify/delete path on DISPOSABLE test objects
# only (create -> modify -> delete -> verify gone), never touching real/production data.
# Mirrors the safe create-and-revert method already used for the prompt override.
set -uo pipefail
source "$(dirname "$0")/00-config.sh"
H=(-H "X-API-Key: $APIKEY" -H "X-Admin-Key: $APIKEY" -H "Content-Type: application/json")
D="$EVID/write-delete-$(ts)"; mkdir -p "$D"; cd "$D"
log(){ echo "=== $1 ===" | tee -a summary.txt; }
call(){ local m="$1" url="$2" data="${3:-}"; shift 3 2>/dev/null || shift $#
  if [[ -n "$data" ]]; then
    curl -s -o "resp.txt" -w "http=%{http_code}\n" -X "$m" "${H[@]}" -d "$data" "$url" | tee -a summary.txt
  else
    curl -s -o "resp.txt" -w "http=%{http_code}\n" -X "$m" "${H[@]}" "$url" | tee -a summary.txt
  fi
  echo "  resp: $(head -c 200 resp.txt)" | tee -a summary.txt; }

TAG="pentest-retest-$(date -u +%s)"   # unique disposable marker

log "A) ADMIN TAB  create(POST) -> update(PUT) -> toggle(PATCH) -> delete(DELETE)"
call POST  "$BACKEND/api/admin/tabs/create" "{\"tab_name\":\"$TAG\",\"label\":\"$TAG\",\"enabled\":true}"
call PUT   "$BACKEND/api/admin/tabs/$TAG/update" "{\"label\":\"$TAG-modified\"}"
call PATCH "$BACKEND/api/admin/tabs/$TAG/toggle" ""
call DELETE "$BACKEND/api/admin/tabs/$TAG/override" ""

log "B) DATA (policy_laws) create(POST) -> modify(PATCH) -> delete(DELETE)  [country code ZZ = non-real test]"
call POST   "$BACKEND/api/info/policy_laws" "{\"country_code\":\"ZZ\",\"title\":\"$TAG\",\"body\":\"disposable test record\"}"
call PATCH  "$BACKEND/api/info/policy_laws/country/ZZ" "{\"title\":\"$TAG-modified\"}"
call DELETE "$BACKEND/api/info/policy_laws/country/ZZ" ""
log "B-verify: GET should now 404"
call GET    "$BACKEND/api/info/policy_laws/country/ZZ" ""

log "C) QDRANT disposable collection: create -> upsert -> update payload -> delete point -> drop collection"
QTAG="retest_$(date -u +%s)"
curl -s -o qc.txt -w "create_coll http=%{http_code}\n" -X PUT "$QDRANT/collections/$QTAG" \
  -H 'Content-Type: application/json' -d '{"vectors":{"size":4,"distance":"Cosine"}}' | tee -a summary.txt
curl -s -o qu.txt -w "upsert http=%{http_code}\n" -X PUT "$QDRANT/collections/$QTAG/points" \
  -H 'Content-Type: application/json' -d '{"points":[{"id":1,"vector":[0.1,0.2,0.3,0.4],"payload":{"m":"orig"}}]}' | tee -a summary.txt
curl -s -o qp.txt -w "setpayload http=%{http_code}\n" -X POST "$QDRANT/collections/$QTAG/points/payload" \
  -H 'Content-Type: application/json' -d '{"payload":{"m":"modified"},"points":[1]}' | tee -a summary.txt
curl -s -o qd.txt -w "delpoint http=%{http_code}\n" -X POST "$QDRANT/collections/$QTAG/points/delete" \
  -H 'Content-Type: application/json' -d '{"points":[1]}' | tee -a summary.txt
curl -s -o qx.txt -w "drop_coll http=%{http_code}\n" -X DELETE "$QDRANT/collections/$QTAG" | tee -a summary.txt
echo
echo "[+] Evidence dir: $D"
echo "[>] For 5.1 (admin) and 5.2 (Qdrant): quote the 2xx on create/modify/delete of the"
echo "    DISPOSABLE objects as proof the write/delete path is real, and state clearly that"
echo "    no production data was altered (ZZ + unique tag + Qdrant throwaway collection, all removed)."
echo "[!] If any admin tab/data route 404s, that endpoint name differs on this build: check"
echo "    $BACKEND/openapi.json and adjust; the prompt-override create/delete already proven in 5.1 stands."
