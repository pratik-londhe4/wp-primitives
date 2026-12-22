---
sidebar_position: 10
sidebar_label: Maintainer guide
---

# Maintainer guide

This page is for work on `rtcamp/wp-primitives` itself. To use the library in a plugin or theme, see [Getting started](getting-started.md).

## Setup and checks

You need PHP 8.2+, Composer, Node.js and Docker.

```bash
composer install
npm ci
npm run wp-env start
```

Run these before opening a pull request:

```bash
composer lint        # PHPCS, rtCampWP ruleset
composer analyse     # PHPStan
npm run lint:js
npm run format:check
npm run test:php     # PHPUnit in the wp-env cli container
```

`composer lint:fix` and `npm run format` fix most lint and formatting errors. `npm run wp-env stop` stops the environment.

`npm run test:php` installs Composer dependencies in the container first (`pretest:php`). `composer test` runs PHPUnit on the host and only works when `tests/phpunit/bootstrap.php` can find a WordPress test suite, for example through `WP_TESTS_DIR`. Starting wp-env doesn't set that up.

For coverage, start wp-env with `npm run wp-env start -- --xdebug=coverage` and run `npm run test:php`. Coverage, caches and the wp-env `debug.log` are written to `tests/_output/`, which git ignores.

CI (`.github/workflows/test-measure.yml`) runs the same lint and format checks, and PHPUnit on PHP 8.2 to 8.4 against WordPress 6.5 to 7.1.

## Tests

- Write the failing test first.
- A test for a class under `inc/` goes at the mirrored path under `tests/phpunit/Integration/` and ends in `Test.php`. Shared test classes go in `tests/phpunit/Fixtures/`.
- Extend `rtCamp\WPPrimitives\Tests\TestCase` and test against real WordPress registrations. Don't mock WordPress functions.
- PHPUnit runs tests in random order, so a test can't depend on another test's state.
- `tests/phpstan/` holds `assertType()` checks that PHPStan analyses. Nothing executes them.

## Changing the library

`inc/Contracts/` is the public API. A changed public or protected signature there, or a new abstract or interface method, breaks every subclass in consuming code. Such a change needs:

- a `feat!:` pull request title and an entry in [upgrading.md](upgrading.md);
- updates to every affected example in `docs/` and to `ai/primitives-php.instructions.md`, which ships to consumers.

Other rules:

- `composer.json` `require` holds only `php`. Tooling goes in `require-dev`.
- New classes use the `rtCamp\WPPrimitives\` namespace, which maps to `inc/`.
- A new `Abstract*` class implements `Registrable` and declares abstract methods only for values the subclass has to supply. Use `Loader` and `Container` for registration and shared instances; don't add another mechanism.
- A new top-level class gets a section in the matching `docs/` page and a line in [index.md](index.md).

PHPCS covers strict types, docblocks, naming and `self::` versus `static::`. `AGENTS.md` lists the few conventions it doesn't check.

## Documentation

The site at <https://opensource.rtcamp.com/wp-primitives/> is built from `docs/` by `.github/workflows/documentation.yml`. It builds on pull requests and pushes to `main` that change `docs/**` or the workflow file, and can be run by hand from the Actions tab.

When a class or method changes, search `README.md`, `docs/`, `.github/CONTRIBUTING.md`, `AGENTS.md` and `ai/primitives-php.instructions.md` for it. [ai-review-system.md](ai-review-system.md) explains how the shipped instructions reach consumers.

## Releasing

Packagist publishes `rtcamp/wp-primitives` from git tags through the repository webhook. [release-please](https://github.com/googleapis/release-please) (`.github/workflows/release.yml`) cuts the tags.

Pull requests are squash-merged, so each title becomes one commit on `main`. release-please reads those titles and keeps a release pull request open that bumps `.release-please-manifest.json` and adds the next `CHANGELOG.md` section. The title's type sets the version bump:

| Change                                                                                           | Title                                                      |
| ------------------------------------------------------------------------------------------------ | ---------------------------------------------------------- |
| A break in `inc/Contracts/` or documented behavior, including a new abstract or interface method | `feat!:`, major                                            |
| New API: a class, an optional method with a default body, a hook                                 | `feat:`, minor                                             |
| A fix that keeps the contract                                                                    | `fix:`, patch                                              |
| Docs, tests, CI, refactors with no behavior change                                               | `docs:`, `test:`, `ci:`, `refactor:`, `chore:`, no release |

Put the `!` in the title. The squash commit body comes from the branch's commits, so a `BREAKING CHANGE:` footer in the PR description never reaches `main`.

To release, review the release pull request and squash-merge it. release-please tags `vX.Y.Z` on the merge commit and publishes a GitHub release with the changelog section as notes. Then check that `composer show rtcamp/wp-primitives --all` lists the new version; if it doesn't after a few minutes, look at the webhook deliveries under Settings > Webhooks.

Don't edit the release pull request or its branch, because release-please rebuilds both on every run. To reword an entry, edit the description of the merged pull request it came from and add:

```text
BEGIN_COMMIT_OVERRIDE
fix: the wording you want
END_COMMIT_OVERRIDE
```

The next release-please run, on any push to `main` or a manual re-run, picks it up.

The release pull request is opened with `GITHUB_TOKEN`, so no workflows run on it. It only changes `CHANGELOG.md` and the manifest, and every commit it lists was already checked, so it can be merged without checks.

Never push a `v*` tag or edit `.release-please-manifest.json` by hand, and never move or delete a published tag. Fix forward with a patch release.
