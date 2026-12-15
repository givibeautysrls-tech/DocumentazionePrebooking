#!/bin/bash
# Scarica il codice di tutti i worker Cloudflare in ./workers-backup
# Richiede le variabili d'ambiente (mai scrivere i valori in questo file):
#   CLOUDFLARE_ACCOUNT_ID  - ID dell'account Cloudflare
#   CLOUDFLARE_API_TOKEN   - token API con permesso "Workers Scripts: Read"

: "${CLOUDFLARE_ACCOUNT_ID:?Imposta CLOUDFLARE_ACCOUNT_ID}"
: "${CLOUDFLARE_API_TOKEN:?Imposta CLOUDFLARE_API_TOKEN}"
ACCOUNT_ID="$CLOUDFLARE_ACCOUNT_ID"
API_TOKEN="$CLOUDFLARE_API_TOKEN"

mkdir -p workers-backup
cd workers-backup || exit

echo "Recupero lista workers..."

curl -s "https://api.cloudflare.com/client/v4/accounts/$ACCOUNT_ID/workers/scripts" \
  -H "Authorization: Bearer $API_TOKEN" \
  -H "Content-Type: application/json" \
  | jq -r '.result[].id' > workers.txt

echo "Download workers..."

while read -r worker; do
  echo "Scarico $worker"
  mkdir -p "$worker"

  curl -s "https://api.cloudflare.com/client/v4/accounts/$ACCOUNT_ID/workers/scripts/$worker" \
    -H "Authorization: Bearer $API_TOKEN" \
    -o "$worker/worker.js"

done < workers.txt

echo "Fatto."
