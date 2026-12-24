#!/usr/bin/env bash
#
# Resolves the consumers that consumer-compat.yml tests: the commit of each one, the PHP version its
# own CI runs PHPStan on, and its PHPUnit matrix.
#
# The matrix is read from the `ci` job of the consumer's .github/workflows/test-measure.yml at that
# commit (the php-versions, wp-versions and test-php-exclude inputs of rtCamp/wp-shared-workflows'
# wp-ci.yml), so it can't drift from the consumer's own CI.
#
# Environment: GH_TOKEN, OWNER, PLUGIN_REF, THEME_REF, and PHPUNIT ("true" to build the matrix).
# Writes the `consumers` and `phpunit-matrix` outputs and a summary table.

set -euo pipefail

consumers='{}'
matrix='[]'
summary="| Consumer | Commit | PHPStan PHP | PHPUnit jobs |"$'\n'"| --- | --- | --- | --- |"

for consumer in plugin-elementary theme-elementary; do
	case "$consumer" in
		plugin-elementary) ref="$PLUGIN_REF" ;;
		theme-elementary) ref="$THEME_REF" ;;
	esac
	repository="$OWNER/$consumer"

	if ! sha="$(gh api "repos/$repository/commits/$ref" --jq .sha)"; then
		echo "::error::Could not resolve '$ref' in $repository."
		exit 1
	fi

	with="$(
		gh api -H 'Accept: application/vnd.github.raw+json' \
			"repos/$repository/contents/.github/workflows/test-measure.yml?ref=$sha" |
			yq -o=json '.jobs.ci.with // {}'
	)"

	# Same default as wp-shared-workflows' ci-lint-php.yml.
	php="$(jq -r '."php-version" // "" | if . == "" then "8.3" else . end' <<<"$with")"

	consumers="$(
		jq -c --arg consumer "$consumer" --arg repository "$repository" --arg sha "$sha" --arg php "$php" \
			'.[$consumer] = {repository: $repository, sha: $sha, php: $php}' <<<"$consumers"
	)"

	cells=0
	if [ "$PHPUNIT" = true ]; then
		if ! cells_json="$(
			jq -ce --arg consumer "$consumer" '
				(."php-versions" | fromjson) as $php
				| (."wp-versions" | fromjson) as $wp
				| (."test-php-exclude" // "[]" | fromjson) as $exclude
				| [
					{consumer: $consumer, php: $php[], wp: $wp[]}
					| select(. as $cell | $exclude | any(to_entries | all(.value == $cell[.key])) | not)
				]
				| select(length > 0)
			' <<<"$with"
		)"; then
			echo "::error::No PHPUnit matrix in $repository's test-measure.yml at $sha: expected php-versions and wp-versions on the ci job."
			exit 1
		fi
		matrix="$(jq -c --argjson cells "$cells_json" '. + $cells' <<<"$matrix")"
		cells="$(jq 'length' <<<"$cells_json")"
	fi

	summary+=$'\n'"| $consumer | [$repository@${sha:0:7}](https://github.com/$repository/commit/$sha) ($ref) | $php | $cells |"
done

{
	echo "consumers=$consumers"
	echo "phpunit-matrix=$matrix"
} >> "${GITHUB_OUTPUT:-/dev/stdout}"

echo "$summary" >> "${GITHUB_STEP_SUMMARY:-/dev/stdout}"
