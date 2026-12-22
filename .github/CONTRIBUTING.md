# Contributing to wp-primitives

`rtcamp/wp-primitives` is a library that rtCamp plugins and themes install with Composer. Everything under `inc/Contracts/` is public API: changing a signature there, or adding an abstract or interface method, breaks consuming code.

## Setup

You need PHP 8.2+, Composer, Node.js and Docker.

```bash
composer install
npm ci
npm run wp-env start
```

## Before you open a pull request

All of these must pass:

```bash
composer lint        # PHPCS; composer lint:fix fixes most errors
composer analyse     # PHPStan
npm run lint:js
npm run format:check # npm run format fixes it
npm run test:php     # PHPUnit against WordPress in wp-env
```

Add a failing test under `tests/phpunit/Integration/`, at the path that mirrors the class in `inc/`, before the fix or feature. [AGENTS.md](../AGENTS.md) lists the conventions PHPCS doesn't check, and the [maintainer guide](../docs/maintainers.md) covers tests, contract changes and releases.

## Pull requests

- The title is a [Conventional Commit](https://www.conventionalcommits.org/) and becomes the changelog entry: `fix:`, `feat:`, or `feat!:` for a breaking change. Pull requests are squash-merged and release-please writes `CHANGELOG.md`, so don't edit it.
- A breaking change also needs an entry in `docs/upgrading.md`.
- Update `docs/`, and `ai/primitives-php.instructions.md` for contract changes, in the same pull request.

## License

By contributing, you agree that your contributions are licensed under [GPL-2.0-or-later](../LICENSE.md).
