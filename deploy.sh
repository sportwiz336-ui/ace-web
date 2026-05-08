#!/data/data/com.termux/files/usr/bin/bash

ACCOUNT_ID="eeb7569672d1e7be46cd84c164dcaadf"
PROJECT_NAME="ace-web"
ROOT_DIR="$HOME/projects/Drafted_By_Kings"
MANIFEST_FILE="manifest.json"

if [ -z "$CF_API_TOKEN" ]; then
  echo "ERROR: CF_API_TOKEN is not set."
  exit 1
fi

cd "$ROOT_DIR" || exit 1

echo "Building manifest..."

echo '{ "version": 1, "files": {' > $MANIFEST_FILE

FIRST=1

# Only include static web files
find . -type f \( -name "*.html" -o -name "*.css" -o -name "*.js" -o -name "*.png" -o -name "*.jpg" -o -name "*.jpeg" -o -name "*.svg" \) | while read -r FILE; do
  CLEAN="${FILE#./}"
  HASH=$(sha256sum "$FILE" | awk '{print $1}')
  MIME=$(file --mime-type -b "$FILE")

  if [ $FIRST -eq 0 ]; then
    echo "," >> $MANIFEST_FILE
  fi
  FIRST=0

  echo -n "\"$CLEAN\": {\"content_type\": \"$MIME\", \"content_hash\": \"sha256-$HASH\"}" >> $MANIFEST_FILE
done

echo '} }' >> $MANIFEST_FILE

echo "Manifest built."

echo "Uploading static files..."

find . -type f \( -name "*.html" -o -name "*.css" -o -name "*.js" -o -name "*.png" -o -name "*.jpg" -o -name "*.jpeg" -o -name "*.svg" \) | while read -r FILE; do
  CLEAN="${FILE#./}"
  echo "Uploading: $CLEAN"

  curl -X PUT \
    -H "Authorization: Bearer $CF_API_TOKEN" \
    --data-binary @"$FILE" \
    "https://api.cloudflare.com/client/v4/accounts/$ACCOUNT_ID/pages/projects/$PROJECT_NAME/files/$CLEAN"
done

echo "Triggering deployment..."

DEPLOY_RESPONSE=$(curl -s -X POST \
  -H "Authorization: Bearer $CF_API_TOKEN" \
  -H "Content-Type: application/json" \
  --data @"$MANIFEST_FILE" \
  "https://api.cloudflare.com/client/v4/accounts/$ACCOUNT_ID/pages/projects/$PROJECT_NAME/deployments")

echo "$DEPLOY_RESPONSE"

