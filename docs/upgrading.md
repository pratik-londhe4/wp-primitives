---
sidebar_position: 9
sidebar_label: Upgrading
---

# Upgrading

This page covers the releases that need code changes in a consuming plugin or theme. [`CHANGELOG.md`](../CHANGELOG.md) lists every change.

## Versioning

The package follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html). Its public API is `inc/Contracts/`: every interface, abstract, trait and public method signature in it.

| Change                                                       | Release | What a consumer does                       |
| ------------------------------------------------------------ | ------- | ------------------------------------------ |
| Rename a member of `inc/Contracts/` or change its signature  | major   | Update subclasses.                         |
| Remove a public method or class anywhere in `inc/`           | major   | Update callers.                            |
| Add an `abstract` method to an existing abstract class       | major   | Implement it in every subclass.            |
| Add an abstract class, interface, utility or optional method | minor   | Nothing.                                   |
| Fix behavior inside an existing method                       | patch   | Usually nothing. Read the changelog entry. |

Require `^2.0`, so Composer takes minor and patch releases and stops before 3.0.

## Upgrade steps

```bash
composer update rtcamp/wp-primitives
composer lint && composer analyse   # in the consuming package
```

Then run the consumer's tests. PHPStan catches most contract changes, such as a missing abstract method or a changed signature.

## 1.x to 2.0

The package was renamed from `rtcamp/wp-framework` to `rtcamp/wp-primitives`. A project keeps working from its `composer.lock`, but `composer update` no longer resolves the old name.

- Require `rtcamp/wp-primitives:^2.0` and remove `rtcamp/wp-framework`.
- Change the namespace from `rtCamp\WPFramework\` to `rtCamp\WPPrimitives\`.
- `AssetLoader::HANDLE_PREFIX` changed from `wp-framework-` to `wp-primitives-`. Update handles that appear as strings, for example in `wp_add_inline_script()`, `wp_localize_script()`, dependency arrays or dequeue calls, or override the constant with the old value.
- The default `ComponentLoader::get_context()` changed from `wp-framework` to `wp-primitives`. This renames the component hooks and asset handles of a subclass that doesn't override it.
- The text domain changed from `wp-framework` to `wp-primitives`. The package ships no translation files.
- The AI rules file is now `ai/primitives-php.instructions.md`. Run the sync again; it removes the old `framework-php.instructions.md` it generated.

The 2.0.0 entry in the changelog has the full list.

## 1.0.0 to 1.0.1

This affects classes that use the `Singleton` trait.

1.0.0 kept singleton instances in a private map keyed by class name. 1.0.1 went back to a `protected static $instance` property, set by `get_instance()` after the constructor returns.

A constructor that can re-enter `get_instance()`, such as a `Main` that loads classes whose constructors call `Main::get_instance()`, has to set the instance first:

```php
protected function __construct() {
    self::$instance = $this;   // before anything that can call get_instance()
    $this->load( [ ContentModule::class ] );
}
```

On 1.0.0 this line failed with "Access to undeclared static property". If you removed it to work around that, put it back. [Getting started](getting-started.md#3-bootstrap) uses the same pattern.

A class and its subclasses share that one property, so don't call `get_instance()` on a subclass of a singleton: whichever class calls it first fills the property for both. Give each singleton its own `use Singleton;`, or use `Shareable` and `get_shared()`. The trait is described in [contracts.md](contracts.md#singleton).

## When an upgrade breaks something

Most failures throw or trigger a notice. Look the message up in [troubleshooting.md](troubleshooting.md), then read the changelog entry for the version you moved to.
