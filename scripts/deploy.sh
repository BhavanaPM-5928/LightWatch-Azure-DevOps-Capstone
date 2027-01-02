#!/bin/sh
set -eu
ACC=$1; CON=$2; ID=$3; SHA=$4; CLIENT=$5
BASE=/opt/lightwatch
ZIP=lightwatch-$ID.zip
cd "$(mktemp -d)"
TOKEN=$(curl -fsS -H Metadata:true "http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https%3A%2F%2Fstorage.azure.com%2F&client_id=$CLIENT" | python3 -c 'import json,sys;print(json.load(sys.stdin)["access_token"])')
for f in $ZIP $ZIP.sha256; do
  curl -fsS -o $f -H "Authorization: Bearer $TOKEN" -H "x-ms-version: 2021-08-06" "https://$ACC.blob.core.windows.net/$CON/$f"
done
sha256sum -c $ZIP.sha256
NEW=$BASE/releases/$ID
mkdir -p $NEW
unzip -oq $ZIP -d $NEW
chmod -R a+rX $NEW
grep -q "$SHA" $NEW/version.json
PREV=$(readlink -f $BASE/current)
ln -sfn $NEW $BASE/current
if curl -fsS http://127.0.0.1/health.json >/dev/null && curl -fsS http://127.0.0.1/version.json | grep -q "$SHA"; then
  echo "DEPLOY_OK new=$NEW previous=$PREV"
else
  ln -sfn "$PREV" $BASE/current
  echo "ROLLED_BACK to $PREV"
  exit 1
fi
