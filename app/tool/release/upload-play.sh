#!/usr/bin/env bash
set -euo pipefail
umask 077

bundle="${1:?Provide a signed Android App Bundle}"
release_ref="${GITHUB_REF:?Provide the annotated release tag ref}"
version="$(sed -n 's/^version: //p' pubspec.yaml)"
temp_dir="$(mktemp -d)"
trap 'rm -rf "$temp_dir"' EXIT

changelogs="$temp_dir/metadata/en-US/changelogs"
mkdir -p "$changelogs"
git for-each-ref --format='%(contents:subject)%0a%0a%(contents:body)' "$release_ref" \
  > "$changelogs/${version##*+}.txt"
printf '%s' "${PLAY_STORE_CREDENTIALS_JSON:?}" > "$temp_dir/play.json"

fastlane supply --json_key "$temp_dir/play.json" \
  --package_name com.shirishkoirala.linkpad \
  --metadata_path "$temp_dir/metadata" \
  --aab "$bundle" --track production --release_status completed \
  --skip_upload_apk true --skip_upload_metadata true \
  --skip_upload_images true --skip_upload_screenshots true
