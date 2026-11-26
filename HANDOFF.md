# Handoff — SecOps Project Report revision (Team 2)

Read this first when you open a **local session on Kali (on the CMU VPN)**.

## DONE (already in this repo, committed)
Report `report/SecOps_Project_Report_Team_2_rev2.docx` — validated, 45 pages:
- **Comment 1 (-0.5):** summary table (2.2) sorted Critical→High→Medium→Low→Informational;
  color + gridlines on the 2.1 and 2.2 tables.
- **Comment 2 (-1.5):** all 18 Section 5 findings reordered by severity and renumbered
  5.1–5.18; every "Result" row rewritten as explicit **Result + Impact** analysis;
  all cross-references remapped to the new numbers and verified.

## TO DO (needs the VPN — scripts do it automatically)
Three comments need a live run against 172.29.108.118. One command does all of it:

```bash
cd <this repo>
export TARGET_IP=172.29.108.118
./run-all.sh                 # direct run (recommended, ground-truth evidence)
# or:
./run-all.sh --openclaw      # route tests through your agents (astra->opus->sonnet-5.5)
```

`run-all.sh` will:
1. prompt once for the public X-API-Key (hidden),
2. run the three re-tests (UDP scan / conclusive upload evidence / modify-delete proof),
3. collect all raw evidence under `evidence/retests/`,
4. bundle **the current report + all evidence + logs** into one file:
   `deliverable/secops-retest-bundle-<timestamp>.zip`.

| Comment | Pts | What the script proves | Report section |
|---------|-----|------------------------|----------------|
| 3 UDP nmap | -1 | lists open/filtered UDP services (or none) | 5.7 SEC-01 |
| 4 upload 500 | -0.5 | benign/EXE/webshell fail identically at storage; malformed fails differently => no content validation, without claiming a file was stored | 5.9 BB-09 |
| 5 modify/delete | -1 | 2xx on create→modify→delete of disposable objects, then removed | 5.1 admin, 5.2 Qdrant |

## AFTER running
Send me (or your local session) the zip or `evidence/retests/`. The rev2 Result rows already
reference these tests as "re-tested"; I splice the figures and finalize the wording per
`retests/SPLICE-NOTES.md`, producing `report/SecOps_Project_Report_Team_2_final.docx`.

## Still needed from you (for the separate Blue Team report, not these comments)
- Red Team time window (exact dates/times, UTC).
- Upanzi Ubuntu hardening scripts in `inputs/hardening-scripts/`.
