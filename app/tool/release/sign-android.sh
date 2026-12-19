#!/usr/bin/env bash
set -euo pipefail

bundle="${1:?Provide the unsigned Android App Bundle}"
signed_bundle="${2:?Provide the signed Android App Bundle path}"
: "${ANDROID_KEYSTORE_BASE64:?Missing ANDROID_KEYSTORE_BASE64}"
: "${ANDROID_STORE_PASSWORD:?Missing ANDROID_STORE_PASSWORD}"
: "${ANDROID_KEY_ALIAS:?Missing ANDROID_KEY_ALIAS}"
: "${ANDROID_KEY_PASSWORD:?Missing ANDROID_KEY_PASSWORD}"

umask 077
keystore="$(mktemp)"
trap 'rm -f "$keystore"' EXIT
printf '%s' "$ANDROID_KEYSTORE_BASE64" | base64 --decode > "$keystore"

jarsigner -keystore "$keystore" \
  -storepass:env ANDROID_STORE_PASSWORD -keypass:env ANDROID_KEY_PASSWORD \
  -signedjar "$signed_bundle" "$bundle" "$ANDROID_KEY_ALIAS"
jarsigner -verify "$signed_bundle"
