# Changelog

All notable changes to `rtcamp/wp-primitives` are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html). From 2.2.0 on, entries are written by [release-please](https://github.com/googleapis/release-please) from the Conventional Commit pull request titles merged to `main`. Don't edit this file by hand; to reword an entry, see [Releasing](docs/maintainers.md#releasing).

### Added

- Repository files for outside contributors. Bug report and feature request issue forms replace blank issues, and `config.yml` sends security reports to private vulnerability reporting. `.github/CODEOWNERS` requests reviews from the maintainers. `.github/labels.yml` records the label set shared across the rtCamp framework repositories, plus this repository's `Scope:` labels, for maintainers to apply with `gh label create --force`. `.github/release.yml` now groups GitHub's generated release notes by those labels. All of it stays under `.github/`, which the Composer archive already leaves out.

## [3.0.0](https://github.com/pratik-londhe4/wp-primitives/compare/v2.2.0...v3.0.0) (2026-12-24)


### ⚠ BREAKING CHANGES

* package, namespace, text domain, AssetLoader handle prefix and ComponentLoader::get_context() default all move from wp-framework to wp-primitives.
* **singleton:** restore protected static $instance storage
* remove XHProf_Profiler (superseded by wp-dev-tools XHProfProfiler) ([#77](https://github.com/pratik-londhe4/wp-primitives/issues/77))
* **encryptor:** convert Encryptor to an injectable instance class ([#46](https://github.com/pratik-londhe4/wp-primitives/issues/46))
* **templates:** replace TemplateLoaderTrait with TemplateLoader class ([#43](https://github.com/pratik-londhe4/wp-primitives/issues/43))
* **assets:** replace AssetLoaderTrait with AssetLoader class ([#34](https://github.com/pratik-londhe4/wp-primitives/issues/34))

### Added

* AbstractFeature + FeatureSelector single-option storage ([#61](https://github.com/pratik-londhe4/wp-primitives/issues/61)) ([e30352c](https://github.com/pratik-londhe4/wp-primitives/commit/e30352cf578fcba49f889f801311b881cc368908))
* add AbstractAbility and AbstractAbilityRegistrar ([#76](https://github.com/pratik-londhe4/wp-primitives/issues/76)) ([d2382f4](https://github.com/pratik-londhe4/wp-primitives/commit/d2382f40ac2438859d3514dadeacb806fbba808b))
* add handle() helper to AssetLoader ([#53](https://github.com/pratik-londhe4/wp-primitives/issues/53)) ([fa9a2b8](https://github.com/pratik-londhe4/wp-primitives/commit/fa9a2b8feecc73cd484740c7d5acc8ff3dfb9bf5))
* **code quality:** type post type and taxonomy options with the stubs' array shapes ([#136](https://github.com/pratik-londhe4/wp-primitives/issues/136)) ([bbf542b](https://github.com/pratik-londhe4/wp-primitives/commit/bbf542b470be84ab7e5b2fcf9ebf5e1e7ef7a6b0))
* **components:** add ComponentLoader for render-only component packages ([#36](https://github.com/pratik-londhe4/wp-primitives/issues/36)) ([f4c2511](https://github.com/pratik-londhe4/wp-primitives/commit/f4c25118d32f9e3fe7a7b55396dc8465ebc989c1))
* make Post Type `menu_icon` optional ([#137](https://github.com/pratik-londhe4/wp-primitives/issues/137)) ([9c29ae8](https://github.com/pratik-londhe4/wp-primitives/commit/9c29ae84d2e47b28b89022395fbc6930ba2be3c8))
* return bool from TemplateLoader::render() ([#153](https://github.com/pratik-londhe4/wp-primitives/issues/153)) ([d8922a1](https://github.com/pratik-londhe4/wp-primitives/commit/d8922a1fb7dd83d392c40aad1d072ed2d9564148))
* scaffold rtcamp/wp-framework package ([4d65672](https://github.com/pratik-londhe4/wp-primitives/commit/4d65672f8a15e2b4fc373d298a35ca6aec2e4aa3))
* ship AI code-review instructions + install/sync tooling ([#39](https://github.com/pratik-londhe4/wp-primitives/issues/39)) ([daf0208](https://github.com/pratik-londhe4/wp-primitives/commit/daf0208ab2e1d9835bf5e664e6c5ffb4e12112d2))
* type post type and taxonomy options with the stubs' array shapes ([bbf542b](https://github.com/pratik-londhe4/wp-primitives/commit/bbf542b470be84ab7e5b2fcf9ebf5e1e7ef7a6b0))
* **utils:** add Cache service with group namespacing + opt-in SWR ([#37](https://github.com/pratik-londhe4/wp-primitives/issues/37)) ([d89f5fd](https://github.com/pratik-londhe4/wp-primitives/commit/d89f5fdefdd126f9d9b1d3a7ecef7179e65e396f))
* **utils:** add Timer utility (named, multi-scope timing) ([#60](https://github.com/pratik-londhe4/wp-primitives/issues/60)) ([1784742](https://github.com/pratik-londhe4/wp-primitives/commit/1784742cbbe1664239be34e859fbec17bef31bb8))
* **utils:** add Transients utility (multi-instance, prefix-namespaced) ([#59](https://github.com/pratik-londhe4/wp-primitives/issues/59)) ([a78a33c](https://github.com/pratik-londhe4/wp-primitives/commit/a78a33c6fef2c7f069bcc4dd3507b653fd61f44d))
* **utils:** add XHProf_Profiler with dual-backend support ([6efe604](https://github.com/pratik-londhe4/wp-primitives/commit/6efe604419aaec3800279f44ccdd44479384fe27))
* **utils:** FeatureSelector + settings page ([#48](https://github.com/pratik-londhe4/wp-primitives/issues/48)) ([df0143b](https://github.com/pratik-londhe4/wp-primitives/commit/df0143b825c5d6cafb933dc639597debc74bd90c))
* **utils:** update XHProf_Profiler to ensure callback execution even without backend ([84b5cfc](https://github.com/pratik-londhe4/wp-primitives/commit/84b5cfc3dc3f32c3fad0ec09d7e6d6e7b97d78fa))


### Fixed

* accept any string slug in TemplateLoader ([#155](https://github.com/pratik-londhe4/wp-primitives/issues/155)) ([92b1d7e](https://github.com/pratik-londhe4/wp-primitives/commit/92b1d7e2ea14acabd830210ab57e7dcd5f99d024))
* **loaders:** guard output buffer, cache reset, and asset paths ([#54](https://github.com/pratik-londhe4/wp-primitives/issues/54)) ([5853c27](https://github.com/pratik-londhe4/wp-primitives/commit/5853c27e3edb5fe5f0e755a8fc8987156372d224))
* read feature names and descriptions when the registry is read ([#102](https://github.com/pratik-londhe4/wp-primitives/issues/102)) ([a4d6dd1](https://github.com/pratik-londhe4/wp-primitives/commit/a4d6dd1ccd2854ef317b4bc4a4353850051a7c86))
* remediate PHPStan level 8 issues ([#117](https://github.com/pratik-londhe4/wp-primitives/issues/117)) ([d70ca3a](https://github.com/pratik-londhe4/wp-primitives/commit/d70ca3a14d7b81cec0299287b6c85d1194f48430))
* return non-empty-string from AssetLoader::handle() ([#149](https://github.com/pratik-londhe4/wp-primitives/issues/149)) ([fd22b3c](https://github.com/pratik-londhe4/wp-primitives/commit/fd22b3c63cdc7eaba9dd2055f3dd54a3d5a5c4b7))
* **singleton:** restore protected static $instance storage ([874ceaf](https://github.com/pratik-londhe4/wp-primitives/commit/874ceafcf806a16e88d1eb0a70200c8202f7f8b1))
* wp-framework audit findings (7) — loader/asset/settings/REST/component hooks ([#69](https://github.com/pratik-londhe4/wp-primitives/issues/69)) ([52e2aea](https://github.com/pratik-londhe4/wp-primitives/commit/52e2aeaec1012177cffc89da46a2ebf80ed263bb))
* wp-framework audit findings (singleton, encryptor key, feature-flag save) + tests ([#68](https://github.com/pratik-londhe4/wp-primitives/issues/68)) ([37d980b](https://github.com/pratik-londhe4/wp-primitives/commit/37d980b7cab3744107bd38442234ec9694f2e04a))


### Miscellaneous

* rename rtcamp/wp-framework to rtcamp/wp-primitives ([#98](https://github.com/pratik-londhe4/wp-primitives/issues/98)) ([931ba9f](https://github.com/pratik-londhe4/wp-primitives/commit/931ba9f4e714b203042eb8f57564397cbf90138f))


### Code Refactoring

* **assets:** replace AssetLoaderTrait with AssetLoader class ([#34](https://github.com/pratik-londhe4/wp-primitives/issues/34)) ([b947582](https://github.com/pratik-londhe4/wp-primitives/commit/b9475822e56b22ea59031357820a8092b8f2d910))
* **encryptor:** convert Encryptor to an injectable instance class ([#46](https://github.com/pratik-londhe4/wp-primitives/issues/46)) ([8058434](https://github.com/pratik-londhe4/wp-primitives/commit/8058434ac0fd72c3994c4ac53bfe67a8dd069513))
* remove XHProf_Profiler (superseded by wp-dev-tools XHProfProfiler) ([#77](https://github.com/pratik-londhe4/wp-primitives/issues/77)) ([2f6e50a](https://github.com/pratik-londhe4/wp-primitives/commit/2f6e50aa90c94da12ee151fad14ba37598844e87))
* **templates:** replace TemplateLoaderTrait with TemplateLoader class ([#43](https://github.com/pratik-londhe4/wp-primitives/issues/43)) ([99a4e77](https://github.com/pratik-londhe4/wp-primitives/commit/99a4e774d9320bb290ec0d563386f485d88e076d))

## [2.2.0](https://github.com/rtCamp/wp-primitives/compare/v2.1.0...v2.2.0) (2026-12-22)


### Added

* **code quality:** type post type and taxonomy options with the stubs' array shapes ([#136](https://github.com/rtCamp/wp-primitives/issues/136)) ([bbf542b](https://github.com/rtCamp/wp-primitives/commit/bbf542b470be84ab7e5b2fcf9ebf5e1e7ef7a6b0))
* make Post Type `menu_icon` optional ([#137](https://github.com/rtCamp/wp-primitives/issues/137)) ([9c29ae8](https://github.com/rtCamp/wp-primitives/commit/9c29ae84d2e47b28b89022395fbc6930ba2be3c8))
* return bool from TemplateLoader::render() ([#153](https://github.com/rtCamp/wp-primitives/issues/153)) ([d8922a1](https://github.com/rtCamp/wp-primitives/commit/d8922a1fb7dd83d392c40aad1d072ed2d9564148))
* type post type and taxonomy options with the stubs' array shapes ([bbf542b](https://github.com/rtCamp/wp-primitives/commit/bbf542b470be84ab7e5b2fcf9ebf5e1e7ef7a6b0))


### Fixed

* accept any string slug in TemplateLoader ([#155](https://github.com/rtCamp/wp-primitives/issues/155)) ([92b1d7e](https://github.com/rtCamp/wp-primitives/commit/92b1d7e2ea14acabd830210ab57e7dcd5f99d024))
* remediate PHPStan level 8 issues ([#117](https://github.com/rtCamp/wp-primitives/issues/117)) ([d70ca3a](https://github.com/rtCamp/wp-primitives/commit/d70ca3a14d7b81cec0299287b6c85d1194f48430))
* return non-empty-string from AssetLoader::handle() ([#149](https://github.com/rtCamp/wp-primitives/issues/149)) ([fd22b3c](https://github.com/rtCamp/wp-primitives/commit/fd22b3c63cdc7eaba9dd2055f3dd54a3d5a5c4b7))

## [2.1.0] - 2026-10-02

### Added

- `FeatureSelector::register()` accepts a closure for a flag's `name` or `description` (#102). `get_features()` calls it when the metadata is read, so translated text is built only when it is shown.

### Changed

- `FeatureSelector::$registered` can now hold those closures. A subclass that reads the property directly should call `get_features()` instead, which still returns strings.

### Fixed

- `AbstractFeature` no longer calls `get_name()` and `get_description()` in its constructor (#102). It registers them as closures, so a feature that translates them with `__()` and is constructed before `init` no longer triggers the WordPress 6.7+ `_load_textdomain_just_in_time` notice. Where notices are displayed, as in wp-env, that notice broke wp-admin login.

## [2.0.0] - 2026-10-01

### Added

- `AbstractAbility` and `AbstractAbilityRegistrar`, base classes for the WordPress 6.9 Abilities API (#76). Abilities default to a fail-closed `manage_options` permission check and opt in to REST or MCP exposure through `meta()`; a registrar registers its category idempotently, so several registrars can share one. Both are inert on WordPress older than 6.9.
- A protected `Encryptor::is_openssl_available()` seam, so the fail-closed "OpenSSL missing" path of `encrypt()` and `decrypt()` is covered by tests.

### Security

- `Encryptor::decrypt()` now rejects any payload shorter than the IV plus a full-length authentication tag. OpenSSL verifies a truncated GCM tag at its truncated length, so a forged 13-byte payload (IV plus one tag byte, empty ciphertext) decrypted to `''` for 1 in 256 tag values instead of failing.

### Fixed

- `Transients` now hashes a namespaced key longer than WordPress' 172-character transient name limit to `h:<md5>`. Such names were truncated by the options table, so the value was never found again on the next request (or, just past the limit, its expiry was silently dropped). Keys within the limit are unchanged.
- `AbstractBlock` registers by block name when the build directory has no `block.json` (a fresh clone, or before `npm run build`). It used to pass the directory to `register_block_type()`, which raised a "Block type names must contain a namespace prefix" notice on every request and registered nothing.
- `sync-ai` also finds packages in site repositories that commit only the root instructions projection, by detecting packages that vendor `rtcamp/wp-primitives`. Before, such repositories got "Nothing to do" and kept the legacy root file after upgrading.
- `sync-ai` prunes only the legacy files it generated and logs the real path of each file it removes.

### Changed

- **BREAKING: the package is now `rtcamp/wp-primitives`** (previously `rtcamp/wp-framework`). Require `rtcamp/wp-primitives:^2.0`. Existing installs keep working from their `composer.lock`, but `composer update` no longer resolves the old name. The new name also changes these defaults:
  - PHP namespace: `rtCamp\WPPrimitives\`.
  - `AssetLoader::HANDLE_PREFIX`: `wp-primitives-`. Default asset handles change, so handles referenced by string in `wp_add_inline_script()`, `wp_localize_script()`, dependency arrays or dequeue calls must be updated. Override the constant to keep the 1.x handles.
  - `ComponentLoader::get_context()`: `wp-primitives`. Subclasses that do not override it get `wp-primitives/component_*` hooks (`before_render`, `after_render`, `asset_handle`, `should_enqueue`) and `wp-primitives-component-*` asset handles. Override `get_context()` to keep the 1.x names.
  - Text domain of the 22 translated strings in `inc/`: `wp-primitives`. No translation files ship with this package; retarget any you maintain.
  - AI rules file: `ai/primitives-php.instructions.md`, synced into consumers as `.github/instructions/primitives-php.instructions.md`.

### Build

- Dist archives (Packagist and GitHub zipballs) no longer include `docs/`, `AGENTS.md`, `CONTRIBUTING.md` or `composer.lock`. `ai/` and `bin/sync-ai-instructions.js` still ship, because consumers run them from `vendor/` via `npm run sync-ai`.
- CI runs on Node 24 (Node 20 reached end of life in April 2026), PHPStan runs at level 6, the documentation action is pinned to a commit, and checkouts no longer persist credentials. Dependabot auto-merge uses GitHub's documented `pull_request` pattern instead of a `workflow_run` trigger with a spoofable `github.actor` check.

### Documentation

- Added implementor getting-started and maintainer workflow guides; corrected Singleton, REST-controller, compatibility, and wp-env test guidance; expanded loader, cache, feature-selector, timer, and utility API coverage.
- Added `docs/upgrading.md` (versioning promise and the 1.0.0 → 1.0.1 `Singleton` migration) and `docs/troubleshooting.md` (symptom → cause for the framework's exceptions, `_doing_it_wrong()` notices, and silent no-ops).
- Install docs are Packagist-first (`composer require rtcamp/wp-primitives:^2.0`), with a VCS `repositories` fallback for installing straight from GitHub.
- Added a worked WP-CLI example to `docs/contracts.md`, the only contract that had none, and a quick-look snippet to the README.
- Corrected the `Loader::load()` snippet in `docs/architecture.md` to match the implementation, and the `AbstractSettingsPage` capability note in `docs/abstracts.md` (the `option_page_capability_*` filter is unconditional).

## [1.0.1] - 2026-07-29

### Fixed

- `Singleton` returns to the ecosystem-standard storage shape: `protected static $instance`, stored by `get_instance()` once the constructor returns. The class-string-keyed private map introduced for 1.0.0 broke a real consumer contract — a heavy constructor assigning `static::$instance = $this;` first so work done during construction can re-enter `get_instance()`, which fataled theme-elementary on 1.0.0 with "Access to undeclared static property". That early-assignment guard is now the documented, tested pattern. Trade-off, also documented on the trait: a class using the trait and its subclasses share one storage slot, so do not call `get_instance()` on a subclass of a singleton.

## [1.0.0] - 2026-07-28

Initial release. Requires PHP 8.2+.

### Added

- **Loaders**
  - `AssetLoader` — registers scripts, styles and script modules from a build directory, reading dependencies and versions from the generated `*.asset.php` manifests, with a `handle()` helper for namespaced handles.
  - `TemplateLoader` — locates and renders templates across the child theme, parent theme and the package's own directory, honouring WordPress' `locate_template()` precedence, with a per-request location cache.
  - `ComponentLoader` — resolves and renders self-contained component packages across the same hierarchy and registers their assets on demand. Render and asset hooks are namespaced per loader context, so one package's listeners never fire for another's.
- **Composition**
  - `Container` and the `Loader` trait — instantiate a list of classes, register hooks for anything `Registrable`, and cache anything `Shareable`.
  - Contracts: `Registrable`, `ConditionallyRegistrable`, `Shareable`, `CLICommand`.
  - `Singleton` trait, storing one instance per concrete class so a parent and subclass never share one.
- **Abstract base classes** — `AbstractModule`, `AbstractFeature`, `AbstractBlock`, `AbstractPostType`, `AbstractTaxonomy`, `AbstractUserRole`, `AbstractShortcode`, `AbstractAdminPage`, `AbstractSettingsPage` and `AbstractRESTController`.
- **Utilities**
  - `Cache` — object-cache wrapper with group namespacing and opt-in stale-while-revalidate.
  - `Encryptor` — authenticated encryption (AES-256-GCM by default), injectable per key domain, with a `key()` seam for sourcing secrets from a KMS or environment. Secrets of any length are derived to a full cipher-length key.
  - `FeatureSelector` and `FeatureSelectorSettingsPage` — feature flags stored in a single option, overridable by PHP constants for hard locks.
  - `Transients` — prefix-namespaced transient access.
  - `Timer` — named, multi-scope timing.
  - `Logger` — levelled logging.
- Reference documentation under `docs/`, a GPL-2.0-or-later `LICENSE.md`, and a WordPress integration test suite running against `@wordpress/env`.

[2.1.0]: https://github.com/rtCamp/wp-primitives/compare/v2.0.0...v2.1.0
[2.0.0]: https://github.com/rtCamp/wp-primitives/compare/v1.0.1...v2.0.0
[1.0.1]: https://github.com/rtCamp/wp-primitives/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/rtCamp/wp-primitives/releases/tag/v1.0.0
