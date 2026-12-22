---
sidebar_position: 2
sidebar_label: Getting started
---

# Getting started

## Requirements

- PHP 8.2 or newer
- WordPress 6.5 or newer
- Composer
- The OpenSSL PHP extension, only if you use `Encryptor`

## Install

```bash
composer require rtcamp/wp-primitives:^2.0
```

The package is on [Packagist](https://packagist.org/packages/rtcamp/wp-primitives). To install from GitHub instead, for a branch or a fork, add the repository to the consuming project's `composer.json` first:

```json
{
  "repositories": [
    {
      "type": "vcs",
      "url": "https://github.com/rtCamp/wp-primitives"
    }
  ]
}
```

`^2.0` accepts minor and patch releases and refuses 3.0. Read [upgrading.md](upgrading.md) before moving to a new major.

Classes live in the `rtCamp\WPPrimitives\` namespace. The plugin or theme requires its own `vendor/autoload.php` and starts its own entry class.

## 1. Write a service

Most classes that add hooks only need `Registrable`:

```php
<?php
declare( strict_types = 1 );

namespace Acme\Example;

use rtCamp\WPPrimitives\Contracts\Interfaces\Registrable;

final class ContentFilters implements Registrable {
    public function register_hooks(): void {
        add_filter( 'the_content', [ $this, 'append_notice' ] );
    }

    public function append_notice( string $content ): string {
        return $content . '<p>' . esc_html__( 'Example is active.', 'acme-example' ) . '</p>';
    }
}
```

For post types, taxonomies, blocks, shortcodes, REST controllers, settings pages, admin pages and user roles, extend the matching [`Abstract*` class](abstracts.md) instead.

## 2. Group services in a module

`AbstractModule` loads a list of classes. Each class must be constructible with no arguments.

```php
<?php
declare( strict_types = 1 );

namespace Acme\Example;

use rtCamp\WPPrimitives\Contracts\Abstracts\AbstractModule;

final class ContentModule extends AbstractModule {
    protected function get_classes(): array {
        return [
            ContentFilters::class,
        ];
    }
}
```

## 3. Bootstrap

The package has no `Main` class; the plugin or theme writes its own.

```php
<?php
/**
 * Plugin Name: Acme Example
 */

declare( strict_types = 1 );

namespace Acme\Example;

use rtCamp\WPPrimitives\Contracts\Traits\Loader;
use rtCamp\WPPrimitives\Contracts\Traits\Singleton;

require_once __DIR__ . '/vendor/autoload.php';

final class Main {
    use Loader;
    use Singleton;

    protected function __construct() {
        // Set the instance before loading: classes created during load may call Main::get_instance().
        self::$instance = $this;

        $this->load( [ ContentModule::class ] );
    }
}

Main::get_instance();
```

A theme does the same from `functions.php`. The constructor loads the modules right away, and each service attaches its callbacks in `register_hooks()`, so work that needs a later hook belongs in those callbacks.

`Main` is `final`, so it assigns `self::$instance`; PHPCS rejects `static::` in a final class. Don't call `get_instance()` on a subclass of a singleton: a class and its subclasses share one stored instance. See [contracts.md](contracts.md#singleton).

## Share a service

The loader keeps no reference to a class unless it implements `Shareable`. Add it only when another class needs the exact instance that was loaded:

```php
use rtCamp\WPPrimitives\Contracts\Interfaces\Shareable;
use rtCamp\WPPrimitives\Utils\Cache;

final class PluginCache extends Cache implements Shareable {
    public function __construct() {
        parent::__construct( 'acme-example' );
    }
}

final class InfrastructureModule extends AbstractModule {
    protected function get_classes(): array {
        return [ PluginCache::class ];
    }

    public function cache(): PluginCache {
        return $this->get_shared( PluginCache::class );
    }
}
```

`get_shared()` only works on the loader that loaded the class, here `InfrastructureModule`, not `Main`. For `Main` to fetch the module itself, the module must also implement `Shareable`. Where you can pass an object through a constructor, do that instead.

Next: [architecture.md](architecture.md) for what `load()` does, and [troubleshooting.md](troubleshooting.md) when something doesn't register.
