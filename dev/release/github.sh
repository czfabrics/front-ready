#!/usr/bin/env bash
set -euo pipefail

version="$(bun --print 'require("./package.json").version')"
tag="v${version}"

if ! git rev-parse --quiet --verify "refs/tags/${tag}" > /dev/null; then
    echo "No ${tag} tag: run dev/release/tag.sh first" >&2
    exit 1
fi

if gh release view "${tag}" > /dev/null 2>&1; then
    echo "Skipping ${tag}: its GitHub release already exists"
    exit 0
fi

prerelease_flags=()
if [[ "${version}" == *-* ]]; then
    prerelease_flags=(--prerelease --latest=false)
fi

gh release create "${tag}" --verify-tag --title "${tag}" "${prerelease_flags[@]}" \
    --notes "$(git tag --list --format='%(contents:body)' "${tag}")"
