#!/usr/bin/env bash
#
# Swaps a consumer's rtcamp/wp-primitives for a local checkout.
#
# Run from the consumer's root after `composer install`. The checkout is installed through a Composer
# path repository at the version in its .release-please-manifest.json, so on a release pull request the
# consumer gets the version that is about to be tagged, and Composer still checks it against the
# consumer's own constraint.
#
# Usage: require-local-primitives.sh <path to the wp-primitives checkout, relative to the consumer>

set -euo pipefail

checkout="${1:?Pass the path to the wp-primitives checkout.}"
version="$(jq -r '."."' "$checkout/.release-please-manifest.json")"

composer config repositories.wp-primitives "$(
	jq -nc --arg url "$checkout" --arg version "$version" \
		'{type: "path", url: $url, options: {symlink: false, versions: {"rtcamp/wp-primitives": $version}}}'
)"

# Requiring the exact version fails here if the consumer's constraint would not accept it, for
# example a major release, instead of silently keeping the Packagist copy.
composer require "rtcamp/wp-primitives:$version" --update-with-dependencies --no-scripts --no-interaction --no-progress

dist_type="$(composer show rtcamp/wp-primitives --format=json | jq -r '.dist.type // empty')"
if [ "$dist_type" != "path" ]; then
	echo "::error::rtcamp/wp-primitives was not installed from $checkout (dist type: '${dist_type:-none}')."
	exit 1
fi

{
	echo "### $(basename "$PWD")"
	echo ""
	echo "- Consumer commit: \`$(git rev-parse --short HEAD)\`"
	echo "- rtcamp/wp-primitives: \`$version\` from \`$(git -C "$checkout" rev-parse --short HEAD)\`"
} >> "${GITHUB_STEP_SUMMARY:-/dev/null}"
