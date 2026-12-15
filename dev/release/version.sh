#!/usr/bin/env bash
set -euo pipefail

if ! git diff --quiet || ! git diff --cached --quiet; then
    echo 'Commit or stash your changes first: the release commit takes the version files.' >&2
    exit 1
fi

name="$(bun --print 'require("./package.json").name')"
version="$(bun --print 'require("./package.json").version')"

leaving_prerelease="$(bun --print '
    const { existsSync, readFileSync } = require("node:fs")
    existsSync(".changeset/pre.json") &&
        JSON.parse(readFileSync(".changeset/pre.json", "utf8")).mode === "exit"
')"

if ! compgen -G '.changeset/*.md' > /dev/null && [[ "${leaving_prerelease}" != 'true' ]]; then
    if [[ -n "$(npm view "${name}@${version}" version 2> /dev/null)" ]]; then
        echo "Nothing to release: v${version} is published and no changeset is pending." >&2
        exit 1
    fi

    if git log --format=%s | grep --fixed-strings --line-regexp "chore(release): v${version}" > /dev/null; then
        echo "Keeping v${version}: bumped but not published yet"
        exit 0
    fi

    echo 'No changeset to release: write one in .changeset/ first.' >&2
    exit 1
fi

changeset version
bun install
bun run generate:readme

version="$(bun --print 'require("./package.json").version')"

git add --all .changeset bun.lock package.json CHANGELOG.md README.md
git commit --message "chore(release): v${version}"
