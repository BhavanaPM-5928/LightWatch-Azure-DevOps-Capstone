#!/usr/bin/env bash
set -Eeuo pipefail

# Required environment variables:
# STORAGE_ACCOUNT
# BLOB_CONTAINER
# BLOB_NAME
# EXPECTED_SHA256
# EXPECTED_COMMIT
# EXPECTED_VERSION
# RELEASE_ID
# VM_IDENTITY_CLIENT_ID

for name in \
  STORAGE_ACCOUNT BLOB_CONTAINER BLOB_NAME \
  EXPECTED_SHA256 EXPECTED_COMMIT EXPECTED_VERSION \
  RELEASE_ID VM_IDENTITY_CLIENT_ID
do
  if [[ -z "${!name:-}" ]]; then
    echo "ERROR: Missing $name"
    exit 1
  fi
done

[[ "$RELEASE_ID" =~ ^[A-Za-z0-9._-]+$ ]] || exit 1
[[ "$EXPECTED_SHA256" =~ ^[a-fA-F0-9]{64}$ ]] || exit 1

BASE="/opt/lightwatch"
RELEASE="$BASE/releases/$RELEASE_ID"
CURRENT="$BASE/current"
TEMP="$BASE/tmp/$RELEASE_ID"

mkdir -p "$BASE/releases" "$BASE/logs" "$BASE/tmp"

LOG="$BASE/logs/deployment-$RELEASE_ID.log"

exec > >(tee -a "$LOG") 2>&1

echo "Deployment started: $(date -u +%FT%TZ)"
echo "Release: $RELEASE_ID"
echo "Commit: $EXPECTED_COMMIT"

PREVIOUS=""

if [[ -L "$CURRENT" ]]; then
  PREVIOUS="$(readlink -f "$CURRENT")"
fi

SWITCHED=0

rollback() {
  local status=$?

  trap - ERR

  echo "Deployment failed with exit code $status"

  if [[ "$SWITCHED" -eq 1 ]]; then
    if [[ -n "$PREVIOUS" && -d "$PREVIOUS" ]]; then
      ln -s "$PREVIOUS" "$CURRENT.rollback"
      mv -Tf "$CURRENT.rollback" "$CURRENT"
      echo "Restored previous release: $PREVIOUS"
    else
      rm -f "$CURRENT"
      echo "No previous release available"
    fi

    systemctl reload nginx || true
  fi

  echo "Deployment failed at $(date -u +%FT%TZ)"
  echo "LIGHTWATCH_DEPLOY_FAILED"

  exit "$status"
}

trap rollback ERR

rm -rf "$TEMP"
mkdir -p "$TEMP"

echo "Authenticating using VM managed identity"

az login \
  --identity \
  --client-id "$VM_IDENTITY_CLIENT_ID" \
  --output none

echo "Downloading release from Azure Blob Storage"

az storage blob download \
  --account-name "$STORAGE_ACCOUNT" \
  --container-name "$BLOB_CONTAINER" \
  --name "$BLOB_NAME" \
  --file "$TEMP/release.zip" \
  --auth-mode login \
  --overwrite true \
  --output none

echo "Checking SHA-256 checksum"

ACTUAL_SHA256="$(sha256sum "$TEMP/release.zip" | awk '{print $1}')"

if [[ "$ACTUAL_SHA256" != "$EXPECTED_SHA256" ]]; then
  echo "Checksum mismatch"
  exit 1
fi

echo "Checksum verified"

if [[ -e "$RELEASE" ]]; then
  echo "Release directory already exists"
  exit 1
fi

mkdir -p "$RELEASE"

unzip -q "$TEMP/release.zip" -d "$RELEASE"

echo "Validating release files"

for file in \
  index.html \
  app.js \
  logic.js \
  styles.css \
  health.json \
  version.json
do
  test -f "$RELEASE/$file"
done

python3 - "$RELEASE/version.json" "$EXPECTED_VERSION" "$EXPECTED_COMMIT" <<'PY'
import json
import sys

path, expected_version, expected_commit = sys.argv[1:]

with open(path, encoding="utf-8") as f:
    data = json.load(f)

assert data.get("version") == expected_version
assert data.get("commit") == expected_commit

print("Version and commit verified")
PY

python3 -m json.tool "$RELEASE/health.json" >/dev/null

echo "Activating release"

ln -s "$RELEASE" "$CURRENT.new"
mv -Tf "$CURRENT.new" "$CURRENT"

SWITCHED=1

nginx -t
systemctl reload nginx

echo "Running HTTP checks"

for path in \
  / \
  /app.js \
  /logic.js \
  /styles.css \
  /health.json \
  /version.json
do
  curl --fail --silent --show-error \
    "http://127.0.0.1$path" >/dev/null
done

python3 - "$EXPECTED_VERSION" "$EXPECTED_COMMIT" <<'PY'
import json
import sys
import urllib.request

expected_version, expected_commit = sys.argv[1:]

with urllib.request.urlopen(
    "http://127.0.0.1/version.json",
    timeout=10
) as response:
    data = json.load(response)

assert data.get("version") == expected_version
assert data.get("commit") == expected_commit

print("Live release version verified")
PY

echo "Previous release: ${PREVIOUS:-none}"
echo "Current release: $RELEASE"
echo "Deployment completed: $(date -u +%FT%TZ)"
echo "LIGHTWATCH_DEPLOY_SUCCESS"

rm -rf "$TEMP"
