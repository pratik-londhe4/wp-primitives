---
sidebar_position: 4
sidebar_label: Contracts
---

# Contracts

The interfaces and traits in `inc/Contracts/`, plus `Container`. They are public API: a renamed method or changed signature is a breaking change.

## Interfaces

### `Registrable`

[`inc/Contracts/Interfaces/Registrable.php`](../inc/Contracts/Interfaces/Registrable.php)

```php
interface Registrable {
    public function register_hooks(): void;
}
```

`register_hooks()` is where a class calls `add_action()` and `add_filter()`. The `Loader` calls it during `load()`; don't call it yourself. Every `Abstract*` class except `AbstractAbility` implements it.

### `ConditionallyRegistrable`

[`inc/Contracts/Interfaces/ConditionallyRegistrable.php`](../inc/Contracts/Interfaces/ConditionallyRegistrable.php)

```php
interface ConditionallyRegistrable extends Registrable {
    public function can_register(): bool;
}
```

The `Loader` still creates the class, but skips `register_hooks()` when `can_register()` returns `false`. Use it for a feature flag, a WP-CLI-only service (`defined( 'WP_CLI' )`) or an admin-only service (`is_admin()`) instead of returning early inside `register_hooks()`.

### `Shareable`

[`inc/Contracts/Interfaces/Shareable.php`](../inc/Contracts/Interfaces/Shareable.php)

```php
interface Shareable {}
```

A marker with no methods. The `Loader` keeps a `Shareable` instance in its `Container`, and `get_shared( ClassName::class )` returns it. Without the marker the loader keeps nothing. A shared instance is hidden shared state, so use it only when another class has to fetch the object and you can't pass it in.

### `CLICommand`

[`inc/Contracts/Interfaces/CLICommand.php`](../inc/Contracts/Interfaces/CLICommand.php)

```php
interface CLICommand {
    public static function get_name(): string;
    public static function get_description(): string;
    public static function run( array $args, array $assoc_args ): void;
}
```

It fixes the shape of a WP-CLI command. Nothing in this package calls `WP_CLI::add_command()`; the consumer registers its commands:

```php
use rtCamp\WPPrimitives\Contracts\Interfaces\CLICommand;
use rtCamp\WPPrimitives\Contracts\Interfaces\ConditionallyRegistrable;

final class ReindexCommand implements CLICommand {
    public static function get_name(): string {
        return 'acme reindex';
    }

    public static function get_description(): string {
        return 'Rebuild the Acme search index.';
    }

    /**
     * @param string[]              $args       Positional arguments.
     * @param array<string, string> $assoc_args Flags.
     */
    public static function run( array $args, array $assoc_args ): void {
        \WP_CLI::success( 'Done.' );
    }
}

final class CliCommands implements ConditionallyRegistrable {
    /** @var array<int, class-string<CLICommand>> */
    private const COMMANDS = [ ReindexCommand::class ];

    public function can_register(): bool {
        return defined( 'WP_CLI' ) && \WP_CLI;
    }

    public function register_hooks(): void {
        foreach ( self::COMMANDS as $command ) {
            \WP_CLI::add_command(
                $command::get_name(),
                [ $command, 'run' ],
                [ 'shortdesc' => $command::get_description() ]
            );
        }
    }
}
```

List `CliCommands` in a module like any other service. `WP_CLI::add_command()` works as soon as WP-CLI has loaded, so it can run straight from `register_hooks()`.

## Traits

### `Loader`

[`inc/Contracts/Traits/Loader.php`](../inc/Contracts/Traits/Loader.php)

| Member                             | Visibility           | Purpose                                                                                                                                                            |
| ---------------------------------- | -------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `load( array $classes ): void`     | `protected`          | Create each class once, register hooks for `Registrable` (honoring `ConditionallyRegistrable`) and keep `Shareable` instances. Each call starts a new `Container`. |
| `get_shared( string $id ): object` | `public`             | Return an instance kept by the last `load()`. Throws `RuntimeException` if `load()` hasn't run or `$id` wasn't loaded as `Shareable`.                              |
| `$container`                       | `private ?Container` | The instance store. Use `get_shared()`.                                                                                                                            |

`load()` is protected, so only the class that uses the trait can start a load: the consumer's `Main` and each `AbstractModule`. Duplicate names in one list load once. A second `load()` replaces the container, so instances shared by the first call can no longer be fetched.

### `Singleton`

[`inc/Contracts/Traits/Singleton.php`](../inc/Contracts/Traits/Singleton.php)

```php
trait Singleton {
    protected static $instance;          // ?static
    protected function __construct() {}  // override in the using class
    public static function get_instance(): static;
    final public function __clone();     // _doing_it_wrong(), blocks cloning
    final public function __wakeup();    // _doing_it_wrong(), blocks unserialize
}
```

- `get_instance()` uses `static::$instance` and `new static()`. Unrelated classes that use the trait get separate instances, but a class and its subclasses share one property. Don't call `get_instance()` on a subclass: whichever class is created first fills the slot for both.
- The protected constructor blocks `new`; the using class overrides it to do setup.
- `get_instance()` stores the instance after the constructor returns. If the constructor can reach `get_instance()` again, for example a `Main` that loads classes which call `Main::get_instance()`, assign the instance first: `self::$instance = $this;` in a final class.
- `__clone()` and `__wakeup()` are final and call `_doing_it_wrong()`.

Keep it for the plugin or theme's `Main`. Elsewhere, prefer constructor injection or `Shareable`.

## `Container`

[`inc/Container.php`](../inc/Container.php) sits in `inc/`, not `inc/Contracts/`, but it is the `Loader`'s storage.

```php
final class Container {
    public function set( string $id, object $instance ): void;
    public function get( string $id ): object;   // throws RuntimeException if absent
    public function has( string $id ): bool;
}
```

It maps class names to objects. It is not a PSR-11 container: no autowiring, factories or resolution. `get()` on a missing key throws a `RuntimeException` naming the class.
