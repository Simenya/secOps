# Where re-test results go in SecOps_Project_Report_Team_2_rev2.docx

The rev2 report already has impact-focused Result rows that *reference* these re-tests.
After running them, add the evidence (a figure + one or two sentences) at these spots:

1. **§5.7 SEC-01** — after the TCP scan block, add the UDP scan command + result table and a
   figure of the nmap output. The Result row already says "A UDP scan of the top service
   ports (nmap -sU) was run … results are recorded in the re-test note"; replace that clause
   with the actual outcome.
2. **§5.9 BB-09** — replace the single 500-screenshot figure with the `summary.txt` table
   showing benign vs exe vs webshell vs malformed statuses; the Result row already says
   "partially confirmed, pending conclusive evidence … a validation-ordering test … was run".
3. **§5.1 WB-01/BB-05** and **§5.2 SEC-05** — add the create→modify→delete status lines as a
   small figure; the Result rows already reference "a representative non-prompt admin
   write/delete … was re-tested" and "destructive modify/delete was confirmed against a
   disposable test point only".

Send me the `evidence/retests/` outputs (or paste the summaries) and I'll splice the figures
and finalize the wording so the three clauses read as completed, not pending.
