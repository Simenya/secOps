# Professor re-tests (comments 3, 4, 5)

These close the three comments that need a **live run against 172.29.108.118 on the CMU
VPN** — which the cloud session cannot reach. Run them from the Kali machine on VPN.

| Comment | Pts | Script | Fixes in report |
|---------|-----|--------|-----------------|
| 3 — UDP nmap scan | -1 | `retest-udp.sh` | §5.7 SEC-01 |
| 4 — HTTP 500 ≠ upload success | -0.5 | `retest-upload.sh` | §5.9 BB-09 |
| 5 — confirm modify/delete via POST/PUT/DELETE | -1 | `retest-write-delete.sh` | §5.1 (admin), §5.2 (Qdrant) |

## Run
```bash
export TARGET_IP=172.29.108.118
# option A: through your OpenClaw agents (astra -> opus -> sonnet-5.5)
./retests/retest-openclaw.sh
# option B: directly (ground-truth evidence; recommended for the figures)
./retests/retest-udp.sh
./retests/retest-upload.sh
./retests/retest-write-delete.sh
```
Evidence lands in `evidence/retests/`. Take a screenshot of each `summary.txt`/`.nmap`
for the report figures.

## What each test proves (what to write back into the findings)
- **UDP (5.7):** list any open/open|filtered UDP services, or state none were found — this
  answers "what about UDP?" directly and shows the scan scope was complete (TCP + UDP).
- **Upload (5.9):** benign, EXE-as-pdf, and PHP-webshell-as-pdf all fail *identically* at the
  S3 storage stage, and a malformed request fails *differently* (422). That proves no
  content validation runs before storage — without ever claiming a file was stored (the
  honest correction to the 500 screenshot).
- **Write/delete (5.1, 5.2):** 2xx on create → modify → delete of **disposable** objects
  (a throwaway admin tab, a `ZZ` test data record, a throwaway Qdrant collection), each
  removed afterward. That substantiates "full read AND write/delete control" with evidence,
  not assertion, and mirrors the safe create-and-revert method already used for prompts.

## Safety
All write tests use unique disposable markers and delete what they create; the Qdrant test
uses its own throwaway collection and never touches `private_vectors`. Confirm you have
current authorization and are on the class VPN before running.
