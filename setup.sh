#!/bin/bash
# One-time Firebase setup for Dawat Billbook. Run in Google Cloud Shell:  bash setup.sh
# Creates the web app config, the Firestore database (Mumbai) and publishes firestore.rules.
set -e
P=${1:-dawat-billbook}
cd "$(dirname "$0")"
echo "Enabling services…"
gcloud services enable firebase.googleapis.com firestore.googleapis.com firebaserules.googleapis.com identitytoolkit.googleapis.com --project "$P"
TOKEN=$(gcloud auth print-access-token)
A="Authorization: Bearer $TOKEN"; U="x-goog-user-project: $P"; J="Content-Type: application/json"

echo "Web app…"
if curl -s -H "$A" -H "$U" "https://firebase.googleapis.com/v1beta1/projects/$P/webApps" | grep -q '"appId"'; then
  echo "  already there"
else
  curl -sf -X POST -H "$A" -H "$U" -H "$J" "https://firebase.googleapis.com/v1beta1/projects/$P/webApps" -d '{"displayName":"Dawat Billbook"}' -o /dev/null
  echo "  created"; sleep 10
fi

echo "Firestore database…"
if gcloud firestore databases describe --database='(default)' --project "$P" >/dev/null 2>&1; then
  echo "  already there"
else
  gcloud firestore databases create --location=asia-south1 --type=firestore-native --project "$P" --quiet
fi

echo "Security rules…"
python3 -c 'import json;print(json.dumps({"source":{"files":[{"name":"firestore.rules","content":open("firestore.rules").read()}]}}))' > /tmp/dawat-rules.json
RS=$(curl -sf -X POST -H "$A" -H "$U" -H "$J" "https://firebaserules.googleapis.com/v1/projects/$P/rulesets" -d @/tmp/dawat-rules.json | python3 -c 'import sys,json;print(json.load(sys.stdin)["name"])')
REL="projects/$P/releases/cloud.firestore"
BODY="{\"name\":\"$REL\",\"rulesetName\":\"$RS\"}"
if ! curl -sf -X PATCH -H "$A" -H "$U" -H "$J" "https://firebaserules.googleapis.com/v1/$REL" -d "{\"release\":$BODY}" -o /dev/null; then
  curl -sf -X POST -H "$A" -H "$U" -H "$J" "https://firebaserules.googleapis.com/v1/projects/$P/releases" -d "$BODY" -o /dev/null
fi
echo "  published $RS"
echo "SETUP-DONE"
