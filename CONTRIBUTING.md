# Contributing

Open issues and pull requests in [shirishkoirala/linkpad](https://github.com/shirishkoirala/linkpad). Keep changes focused on a concrete behavior, with tests appropriate to the risk.

## Branch names

Use `<type>/<short-kebab-case-description>` for new work. Branch from `dev` for routine changes and target `dev` in the pull request.

| Prefix | Use | Example |
| --- | --- | --- |
| `feature/` | New user-facing behavior | `feature/custom-keyboard-shortcuts` |
| `fix/` | A bug fix for the normal development cycle | `fix/pairing-qr-decoding` |
| `hotfix/` | An urgent fix for a shipped release | `hotfix/desktop-startup-crash` |
| `docs/` | Documentation-only changes | `docs/desktop-setup` |
| `chore/` | Tooling, CI, or repository maintenance | `chore/branch-cleanup-command` |
| `refactor/` | Code or project layout changes that preserve behavior | `refactor/reorganize-app-server` |

For a hotfix, branch from the affected release branch or tag and bring the fix back into `dev`.

## Checks

Run the Go checks from `server/`:

```sh
go test -race ./...
go vet ./...
```

From the repository root, check Windows packaging with:

```sh
python3 app/tool/test_package_windows.py
```

For shared Flutter changes, from `app/`:

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --concurrency=1
```

Build affected platforms as well. See [desktop packaging guide](docs/release/desktop.md) for dependencies and [Windows input](docs/desktop/windows-input.md) for native and Docker test limits. A successful cross-build is not a substitute for native input testing.

## Clean up merged branches

With `just` installed, preview branches whose tips are merged into `origin/dev`:

```sh
just clean-branches
just clean-branches --remote
```

Add `--apply` to delete the listed branches. Without `--remote`, deletion is local only. You can also run `bash scripts/clean-merged-branches` from the repository root with the same flags. The command fetches and prunes `origin`, skips `dev`, `master`, `main`, and branches checked out in any worktree, and leaves squash-merged branches for manual review when their original commits are absent from `origin/dev`.

## Compatibility and security

Keep the wire specification, JSON schema, Go server and Flutter clients consistent. Negotiate new capabilities so older peers remain usable. Advertise input only when a working backend and the necessary desktop permissions are available.

Preserve existing saved identities and computer migrations. Never commit pairing state, private keys, signing credentials or real pairing codes. Discovery must not substitute for certificate verification. Discuss incompatible protocol or storage changes before implementation.

Current follow-up work includes signed desktop distribution, physical installer/tray/startup checks, Wayland support, certificate renewal and finer per-device permissions. Windows/Linux input, nearby discovery and live device revocation already exist.

Report vulnerabilities privately using the contact in [SECURITY.md](SECURITY.md).
