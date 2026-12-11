#!/bin/bash
# Deploys index.html to Firebase Hosting (site dawat-billbook) using your Cloud Shell login.
# Run in Google Cloud Shell:  bash deploy.sh
set -e
P=${1:-dawat-billbook}
cd "$(dirname "$0")"
TOKEN=$(gcloud auth print-access-token)
A="Authorization: Bearer $TOKEN"; U="x-goog-user-project: $P"; J="Content-Type: application/json"
H=https://firebasehosting.googleapis.com/v1beta1
js(){ python3 -c "import sys,json;d=json.load(sys.stdin);print(d$1)"; }

gzip -9cn index.html > /tmp/dawat-index.gz
S=$(sha256sum /tmp/dawat-index.gz | cut -d' ' -f1)

V=$(curl -sf -X POST -H "$A" -H "$U" -H "$J" "$H/sites/$P/versions" \
  -d '{"config":{"headers":[{"glob":"**","headers":{"Cache-Control":"no-cache"}}]}}' | js '["name"]')
echo "Version: $V"

R=$(curl -sf -X POST -H "$A" -H "$U" -H "$J" "$H/$V:populateFiles" -d "{\"files\":{\"/index.html\":\"$S\"}}")
UP=$(echo "$R" | js '["uploadUrl"]')
NEED=$(echo "$R" | js '.get("uploadRequiredHashes",[])')
if [[ "$NEED" == *"$S"* ]]; then
  curl -sf -X POST -H "$A" -H "$U" -H "Content-Type: application/octet-stream" \
    --data-binary @/tmp/dawat-index.gz "$UP/$S" -o /dev/null
  echo "Uploaded index.html"
else
  echo "index.html already on Firebase"
fi

curl -sf -X PATCH -H "$A" -H "$U" -H "$J" "$H/$V?update_mask=status" -d '{"status":"FINALIZED"}' -o /dev/null
curl -sf -X POST -H "$A" -H "$U" -H "$J" "$H/sites/$P/releases?versionName=$V" -d '{}' -o /dev/null
echo "DEPLOYED: https://$P.web.app"
