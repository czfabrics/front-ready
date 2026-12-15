#!/usr/bin/env bash
set -euo pipefail

release_directory="$(dirname "$0")"

bash "${release_directory}/version.sh"
git push

bash "${release_directory}/tag.sh"

version="$(bun --print 'require("./package.json").version')"
tag="v${version}"

git push --force origin "refs/tags/${tag}"

npm_tag='latest'
if [[ "${version}" == *-* ]]; then
    prerelease="${version#*-}"
    npm_tag="${prerelease%%.*}"
fi

read -r -p "Publish ${tag} to npm under the ${npm_tag} tag and create its GitHub release? This cannot be undone. [y/N] " answer

if [[ "${answer}" != 'y' ]]; then
    echo 'Stopped before publishing: run bun run release again to resume.'
    exit 0
fi

bun publish "--tag=${npm_tag}"

bash "${release_directory}/github.sh"
