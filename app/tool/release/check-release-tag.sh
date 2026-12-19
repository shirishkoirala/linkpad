#!/usr/bin/env bash
set -euo pipefail

release_ref="${1:-${GITHUB_REF:?Provide the release tag ref}}"
release_branch="${2:-refs/remotes/origin/master}"
version="$(sed -n 's/^version: //p' pubspec.yaml)"
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+\+[1-9][0-9]*$ || "$release_ref" != "refs/tags/v${version%%+*}" ]]; then
  echo "Release tag must match the version in pubspec.yaml (vMAJOR.MINOR.PATCH)." >&2
  exit 1
fi

if [[ "$(git rev-parse "$release_ref^{commit}")" != "$(git rev-parse HEAD)" ]] ||
  ! git merge-base --is-ancestor HEAD "$release_branch"; then
  echo "Check out the release tag from the release branch." >&2
  exit 1
fi

notes="$(git for-each-ref --format='%(contents:subject)%0a%0a%(contents:body)' "$release_ref")"
if [[ "$(git cat-file -t "$release_ref")" != tag || -z "${notes//[[:space:]]/}" || "${#notes}" -gt 500 ]]; then
  echo "Use an annotated tag with release notes of at most 500 characters." >&2
  exit 1
fi
