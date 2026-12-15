#!/usr/bin/env bash
set -euo pipefail

name="$(bun --print 'require("./package.json").name')"
version="$(bun --print 'require("./package.json").version')"
tag="v${version}"

changes="$(awk -v version="${version}" '
    /^## / { if (found) exit; if ($2 == version) { found = 1; next } }
    found { print }
' CHANGELOG.md | sed -e '/./,$!d' -e :a -e '/^\n*$/{$d;N;ba' -e '}')"

if [[ -z "${changes}" ]]; then
    echo "No ${version} section in CHANGELOG.md" >&2
    exit 1
fi

git tag --force "${tag}" --cleanup=whitespace \
    --message "Release ${name} ${version}" --message "${changes}"
echo "Tagged ${tag}"
