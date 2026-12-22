<h1 align="center">wp-primitives</h1>

<p align="center">
  <a href="LICENSE.md"><img src="https://img.shields.io/badge/license-GPL--2.0--or--later-blue.svg" alt="License: GPL-2.0-or-later"></a>
  <img src="https://img.shields.io/badge/PHP-8.2%2B-777bb4.svg" alt="PHP 8.2+">
  <img src="https://img.shields.io/badge/runtime%20dependencies-0-brightgreen.svg" alt="Zero runtime dependencies">
</p>

<p align="center">
  Contracts, base classes, loaders and utilities for WordPress plugins and themes, as the Composer package <code>rtcamp/wp-primitives</code>.
</p>

---

A plugin or theme requires `rtcamp/wp-primitives` and loads it from its own `vendor/`. It needs PHP 8.2+ and WordPress 6.5+, and `composer.json` requires nothing but PHP.

It contains:

- the `Registrable`, `ConditionallyRegistrable` and `Shareable` contracts, the `Loader` trait and `Container`;
- `Abstract*` base classes for post types, taxonomies, blocks, REST controllers, admin and settings pages, and more;
- `AssetLoader`, `ComponentLoader` and `TemplateLoader`;
- the `Encryptor`, `Cache`, `Logger`, `Transients`, `FeatureSelector` and `Timer` utilities.

```bash
composer require rtcamp/wp-primitives:^2.0
```

Documentation: <https://opensource.rtcamp.com/wp-primitives/>, built from [`docs/`](docs/index.md). Start with [Getting started](docs/getting-started.md).

## Contributing

See [CONTRIBUTING.md](.github/CONTRIBUTING.md). Report bugs and request features in [issues](https://github.com/rtCamp/wp-primitives/issues).

## License

[GPL-2.0-or-later](LICENSE.md) © rtCamp

<p align="center">
  <a href="https://rtcamp.com"><img src="https://n8e0ka87m9.gdcdn.us/kfnbt046p8/GitHub_Banner.webp" alt="rtCamp" width="100%"></a>
</p>
