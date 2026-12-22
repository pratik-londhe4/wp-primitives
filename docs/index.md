---
sidebar_position: 1
sidebar_label: Overview
---

# wp-primitives

`rtcamp/wp-primitives` is a Composer library for WordPress plugins and themes. It is not a plugin: a plugin or theme requires it and loads it from `vendor/`. It contains:

- the registration contracts (`Registrable`, `ConditionallyRegistrable`, `Shareable`), the `Loader` and `Singleton` traits, and `Container`;
- `Abstract*` base classes for modules, feature flags, post types, taxonomies, blocks, shortcodes, REST controllers, admin and settings pages, user roles and abilities;
- `AssetLoader`, `ComponentLoader` and `TemplateLoader` for built assets, PHP components and template parts;
- the `Encryptor`, `Cache`, `Logger`, `Transients`, `FeatureSelector` and `Timer` utilities.

`composer.json` requires nothing but PHP. Everything under `inc/Contracts/` is public API, so a change to it is a breaking change.

| Page                                    | Covers                                                                      |
| --------------------------------------- | --------------------------------------------------------------------------- |
| [Getting started](getting-started.md)   | Install, bootstrap, a first module and a shared service                     |
| [Architecture](architecture.md)         | How `load()` turns a list of classes into hooks                             |
| [Contracts](contracts.md)               | The interfaces, the `Loader` and `Singleton` traits, and `Container`        |
| [Abstracts](abstracts.md)               | What each `Abstract*` class registers and what a subclass implements        |
| [Loaders](loaders.md)                   | `AssetLoader`, `ComponentLoader` and `TemplateLoader`                       |
| [Utilities](utilities.md)               | `Encryptor`, `Cache`, `Logger`, `Transients`, `FeatureSelector` and `Timer` |
| [Troubleshooting](troubleshooting.md)   | Exceptions, notices and silent no-ops, by symptom                           |
| [Upgrading](upgrading.md)               | Versioning, and the releases that need changes in consuming code            |
| [Maintainer guide](maintainers.md)      | Working on this repository                                                  |
| [AI review system](ai-review-system.md) | How the shipped Copilot instructions reach consuming repositories           |
