#!/usr/bin/env bash
#
# Swaps a consumer's rtcamp/wp-primitives for a local checkout.
#
# Run from the consumer's root after `composer install`. The checkout's HEAD is exported with
# `git archive` into .wp-primitives-dist/, so export-ignore rules apply as they do to the Packagist
# zip, and installed from there through a Composer path repository, at the version in the
# checkout's .release-please-manifest.json. On a release pull request that is the version about to
# be tagged.
#
# The consumer's own constraint stays in place and only rtcamp/wp-primitives is updated in its lock
# file, plus its own dependencies if the new version needs that. A version the constraint does not
# accept, such as a major release, fails here.
#
# This edits the consumer's composer.json and composer.lock; restore both with git afterwards when
# running it locally.
#
# Usage: require-local-primitives.sh <path to the wp-primitives checkout>

set -euo pipefail

checkout="${1:?Pass the path to the wp-primitives checkout.}"
# Inside the consumer and relative, so the path also resolves in its wp-env containers.
dist=".wp-primitives-dist"

version="$(jq -r '."." // empty' "$checkout/.release-please-manifest.json")"
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
	echo "::error::No release version in $checkout/.release-please-manifest.json (got '$version')."
	exit 1
fi

rm -rf "$dist"
mkdir "$dist"
git -C "$checkout" archive --format=tar HEAD | tar -x -C "$dist"

composer config repositories.wp-primitives "$(
	jq -nc --arg url "$dist" --arg version "$version" \
		'{type: "path", url: $url, options: {symlink: false, versions: {"rtcamp/wp-primitives": $version}}}'
)"

if ! composer update rtcamp/wp-primitives --with-dependencies --minimal-changes --no-scripts --no-interaction --no-progress; then
	constraint="$(jq -r '.require["rtcamp/wp-primitives"] // "none"' composer.json)"
	echo "::error::Could not install rtcamp/wp-primitives $version from $checkout. $(basename "$PWD") requires '$constraint'; if that does not accept $version, widen it in the consumer first."
	exit 1
fi

# On a second local run with the same version, `composer update` sees no change and keeps the old
# copy, so always copy the export again.
composer reinstall rtcamp/wp-primitives --no-scripts --no-interaction --no-progress

installed="$(composer show rtcamp/wp-primitives --format=json | jq -r '[.versions[0], .dist.type] | join(" ")')"
if [ "$installed" != "$version path" ]; then
	echo "::error::Expected rtcamp/wp-primitives $version from $dist, but Composer installed: $installed."
	exit 1
fi

echo "Installed rtcamp/wp-primitives $version from $checkout at $(git -C "$checkout" rev-parse --short HEAD)."
