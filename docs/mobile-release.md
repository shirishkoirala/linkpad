# Mobile store releases

Linkpad uses GitHub-hosted Actions runners. The Flutter controller workflow checks pushes and pull requests, including forks. Store releases use a separate workflow with read-only repository permissions and GitHub environment secrets.

## Configure GitHub

Create `google-play-production` and `app-store-production` under the repository's **Settings → Environments**. For each environment, limit deployment to tags matching `v*.*.*` and set a required reviewer. Keep the credentials scoped to their environment. Use a tag ruleset to restrict who can create, update, or delete matching release tags.

| Environment | Secret | Value |
| --- | --- | --- |
| `google-play-production` | `ANDROID_KEYSTORE_BASE64` | Base64-encoded Linkpad Play upload keystore |
| `google-play-production` | `ANDROID_STORE_PASSWORD` | Keystore password |
| `google-play-production` | `ANDROID_KEY_ALIAS` | Upload key alias |
| `google-play-production` | `ANDROID_KEY_PASSWORD` | Upload key password |
| `google-play-production` | `PLAY_STORE_CREDENTIALS_JSON` | Service account JSON with production release access to Linkpad |
| `app-store-production` | `IOS_DISTRIBUTION_P12_BASE64` | Base64-encoded Apple Distribution certificate and private key in a P12 |
| `app-store-production` | `IOS_DISTRIBUTION_P12_PASSWORD` | P12 password |
| `app-store-production` | `IOS_PROVISIONING_PROFILE_BASE64` | Base64-encoded App Store provisioning profile for Linkpad and the distribution certificate |
| `app-store-production` | `APP_STORE_CONNECT_KEY_JSON` | Fastlane API key JSON with `key_id`, `issuer_id`, and the PEM private key in `key`. The key must have permission to submit the app for review. |

The existing app records must use `com.shirishkoirala.linkpad`. Ensure required store metadata, agreements, review details, and compliance answers are ready before submitting. To encode a binary secret on macOS, pipe it through `base64 < path/to/file | tr -d '\n'` and enter the result directly into GitHub's secret field.

See [GitHub environment configuration](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments).

## Release both apps

1. Update `mobile/pubspec.yaml` to `MAJOR.MINOR.PATCH+BUILD`. Pick a new version and a build number higher than those already uploaded to the stores.
2. Merge the release commit into `master`. Create an annotated `vMAJOR.MINOR.PATCH` tag on that commit. Use the tag message for the English store release notes, up to 500 characters.
3. Push the tag. Version tags also trigger the existing desktop release workflow.
4. Approve the two mobile deployments in GitHub Actions. Android publishes to Google Play production subject to Play review and publishing settings. iOS submits the build to App Review and requests automatic release after approval.
5. Check both store dashboards. If one upload fails, check whether the store accepted the build before rerunning that job. If a replacement build is needed, increment the version and build number and create a fresh tag.

The workflow keeps the unsigned Android bundle for seven days. Signed binaries and signing credentials stay on the release runners during the job.
