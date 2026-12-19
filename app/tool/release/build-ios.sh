#!/usr/bin/env bash
set -euo pipefail
umask 077

temp_dir="$(mktemp -d)"
keychain="$temp_dir/signing.keychain-db"
previous_keychains=()
search_list_changed=false
installed_profile=

cleanup() {
  local status=$?
  if [[ -n "$installed_profile" ]]; then
    if [[ -f "$temp_dir/previous.mobileprovision" ]]; then
      mv -f "$temp_dir/previous.mobileprovision" "$installed_profile" || status=1
    else
      rm -f "$installed_profile" || status=1
    fi
  fi
  if [[ "$search_list_changed" == true ]]; then
    security list-keychains -d user -s ${previous_keychains[@]+"${previous_keychains[@]}"} || status=1
  fi
  if [[ -f "$keychain" ]]; then
    security delete-keychain "$keychain" || status=1
  fi
  rm -rf "$temp_dir"
  exit "$status"
}
trap cleanup EXIT

printf '%s' "${IOS_DISTRIBUTION_P12_BASE64:?}" | base64 -D > "$temp_dir/distribution.p12"
printf '%s' "${IOS_PROVISIONING_PROFILE_BASE64:?}" | base64 -D > "$temp_dir/app.mobileprovision"

search_list="$(security list-keychains -d user)"
while IFS= read -r existing_keychain; do
  [[ -z "$existing_keychain" ]] || previous_keychains+=("$existing_keychain")
done < <(sed -E 's/^[[:space:]]*"//; s/"$//' <<< "$search_list")
search_list_changed=true

password="$(openssl rand -hex 24)"
security create-keychain -p "$password" "$keychain"
security set-keychain-settings -lut 3600 "$keychain"
security unlock-keychain -p "$password" "$keychain"
security import "$temp_dir/distribution.p12" -k "$keychain" \
  -P "${IOS_DISTRIBUTION_P12_PASSWORD:?}" -T /usr/bin/codesign
security set-key-partition-list -S apple-tool:,apple: -s -k "$password" "$keychain"
security list-keychains -d user -s "$keychain" ${previous_keychains[@]+"${previous_keychains[@]}"}

security cms -D -i "$temp_dir/app.mobileprovision" > "$temp_dir/profile.plist"
uuid="$(/usr/libexec/PlistBuddy -c 'Print :UUID' "$temp_dir/profile.plist")"
export IOS_PROFILE_NAME
IOS_PROFILE_NAME="$(/usr/libexec/PlistBuddy -c 'Print :Name' "$temp_dir/profile.plist")"
profiles="$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles"
mkdir -p "$profiles"
profile_path="$profiles/$uuid.mobileprovision"
if [[ -f "$profile_path" ]]; then
  cp -p "$profile_path" "$temp_dir/previous.mobileprovision"
fi
installed_profile="$profile_path"
cp "$temp_dir/app.mobileprovision" "$installed_profile"

unset IOS_DISTRIBUTION_P12_BASE64 IOS_DISTRIBUTION_P12_PASSWORD IOS_PROVISIONING_PROFILE_BASE64

fastlane build_ios
