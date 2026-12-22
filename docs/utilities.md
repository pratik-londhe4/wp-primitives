---
sidebar_position: 7
sidebar_label: Utilities
---

# Utilities

Classes under `inc/Utils/`. They take no part in loading: a service creates one, receives one, or shares one through a `Shareable` subclass. Most take the package slug in the constructor, so two packages using the same names don't collide.

| Class                                                         | Purpose                                                                       |
| ------------------------------------------------------------- | ----------------------------------------------------------------------------- |
| [`Encryptor`](#encryptor)                                     | AES-256-GCM encryption for values stored in the database                      |
| [`Cache`](#cache)                                             | Object cache wrapper with namespaced groups and a stale-while-revalidate read |
| [`Logger`](#logger)                                           | Writes to `error_log()` when `WP_DEBUG` is on                                 |
| [`Transients`](#transients)                                   | Transient API wrapper that prefixes every key                                 |
| [`FeatureSelector`](#featureselector)                         | Feature flags stored in one option per package                                |
| [`FeatureSelectorSettingsPage`](#featureselectorsettingspage) | Settings page with a checkbox per flag                                        |
| [`Timer`](#timer)                                             | Named timers that can start in one hook and stop in another                   |

`Container` is in `inc/` and documented in [contracts.md](contracts.md#container).

## Encryptor

[`inc/Utils/Encryptor.php`](../inc/Utils/Encryptor.php) encrypts values such as API tokens before they are stored. The default cipher is `aes-256-gcm`.

```php
$enc   = new Encryptor( $key );
$blob  = $enc->encrypt( $secret );   // base64 string, or false
$plain = $enc->decrypt( $blob );     // original string, or false
```

- The constructor accepts only GCM ciphers and throws an `InvalidArgumentException` for any other, such as `aes-256-cbc`, because the stored layout (IV, tag, ciphertext) is specific to GCM.
- The key can be any length. It is hashed with SHA-256 and cut to the cipher's key length.
- Each call uses a new random IV, so the same value encrypts differently every time. Don't compare ciphertexts.
- `decrypt()` returns `false` when the input isn't base64, is too short or fails authentication because it was modified. Check for `false`.
- Without the OpenSSL extension, both methods call `_doing_it_wrong()` and return `false`.
- With no key, `key()` throws a `RuntimeException`. Override this protected method to read the key from another source, such as an environment variable or a KMS; it must throw rather than return an empty string.
- Generating, storing and rotating the key is up to the consumer.

## Cache

[`inc/Utils/Cache.php`](../inc/Utils/Cache.php) wraps the WordPress object cache functions and prefixes each group with a context, so packages sharing an object cache can use the same group name.

```php
$cache = new Cache( 'my-plugin' );
$nav   = $cache->remember( 'nav_items', fn() => build_nav(), 'theme', 300 );
```

With the context `my-plugin`, the group `theme` becomes `my-plugin:theme` and the empty group becomes `my-plugin`. Without a context, groups are left as they are. Override `resolve_group()` to change this.

| Method                                                          | Behavior                                                                         |
| --------------------------------------------------------------- | -------------------------------------------------------------------------------- |
| `get( $key, $group = '', $force = false, &$found = null )`      | Read a value. `$found` tells a miss from a stored falsy value.                   |
| `set( $key, $value, $group = '', $expiration = 0 )`             | Store a value. `0` means no expiry.                                              |
| `delete( $key, $group = '' )`                                   | Delete one key. The `remember_swr()` companion keys stay.                        |
| `flush_group( $group )`                                         | Flush the group, or return `false` if the cache backend can't flush groups.      |
| `remember( $key, $callback, $group = '', $expiration = 0 )`     | Return a hit, or call `$callback`, store its result and return it.               |
| `remember_swr( $key, $callback, $group = '', $expiration = 0 )` | Like `remember()`, but other callers get a stale copy while one caller rebuilds. |

Use `remember_swr()` for keys that are read often and slow to rebuild:

```php
$feed = $cache->remember_swr( 'home_feed', fn() => build_feed(), 'theme', 300 );
```

- If the value has expired but its stale copy hasn't, the caller that takes the lock rebuilds the value. Every caller, that one included, gets the stale copy for this request.
- If neither exists, the caller that takes the lock rebuilds and returns the new value. The others check again twice, 50 ms apart, then call `$callback` themselves.
- If `$callback` throws, nothing is cached, the lock is released and the exception reaches the caller.

The stale copy is stored at `{key}_stale` for twice the expiration, and the lock at `{key}_lock` for 30 seconds, so don't use keys that end in `_stale` or `_lock`. With an expiration of `0`, no stale copy is written. `delete()` leaves both companions in place; flush the group to remove an entry completely.

Locks are shared between PHP workers only with a persistent object cache such as Redis or Memcached. With WordPress's default per-request cache, `remember_swr()` behaves like `remember()`.

## Logger

[`inc/Utils/Logger.php`](../inc/Utils/Logger.php) writes one line per call to `error_log()`, with a prefix that shows which package wrote it.

```php
$log = new Logger( 'my-plugin' );
$log->info( 'Cache warmed', [ 'items' => 42 ] );
// [INFO] [my-plugin] Cache warmed {"items":42}
```

- Nothing is written unless `WP_DEBUG` is true, so calls can stay in shipped code. Override the protected `is_enabled()` to use another condition.
- The methods are `debug()`, `info()`, `warning()`, `error()` and `log( $level, $message, $context )`. The names follow PSR-3, but the class doesn't implement `Psr\Log\LoggerInterface`, and the package doesn't require `psr/log`.
- The prefix defaults to `rtcamp`. The context array is appended as JSON, and left out when empty.

## Transients

[`inc/Utils/Transients.php`](../inc/Utils/Transients.php) wraps `get_transient()`, `set_transient()` and `delete_transient()` and prefixes every key, so two modules can both store `user_count`. Each module creates its own instance.

```php
$store = new Transients( 'my-module' );
$store->set( 'user_count', 42, HOUR_IN_SECONDS );
$store->get( 'user_count' );   // 42
$store->delete( 'user_count' );
```

- The transient name is `<length of prefix>:<prefix>_<key>`, so `( 'mod', 'a_b' )` and `( 'mod_a', 'b' )` stay different.
- A name longer than 172 characters, the longest WordPress can store, becomes `h:` followed by its MD5 hash.
- `set()` keeps a value for one day by default. `0` means no expiry.
- It uses regular transients, not site transients. Override the protected `resolve_key()` to change the naming.

## FeatureSelector

[`inc/Utils/FeatureSelector.php`](../inc/Utils/FeatureSelector.php) registers a package's feature flags and stores their state in one option.

```php
$features = new FeatureSelector( 'my-plugin' );
$features->register( [ 'dark-mode' => [ 'name' => 'Dark mode' ] ] );

if ( $features->is_enabled( 'dark-mode' ) ) {
    // ...
}
```

`is_enabled()` returns `false` for a flag that was never registered. For a registered flag it returns the first of:

1. the flag's constant, such as `MY_PLUGIN_FEATURE_DARK_MODE` in `wp-config.php` (the string `'false'` counts as false);
2. the value stored in the option;
3. `true`. Flags are on until something turns them off.

| Method                                | Behavior                                                                                                                                                                                                   |
| ------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `register( $features )`               | Take a slug, a list of slugs, a `slug => metadata` map or a mix. Metadata keys are `name` (default: the slug) and `description`. Either can be a closure, which runs when `get_features()` reads the flag. |
| `is_enabled( $flag )`                 | See above.                                                                                                                                                                                                 |
| `enable( $flag )`, `disable( $flag )` | Store the state and return whether the option changed. An unregistered flag triggers `_doing_it_wrong()` and returns `false`.                                                                              |
| `get_registered()`                    | Registered slugs, in registration order.                                                                                                                                                                   |
| `get_features()`                      | Metadata keyed by slug, with closures resolved.                                                                                                                                                            |
| `get_context()`                       | The context exactly as passed to the constructor.                                                                                                                                                          |
| `shared_option_key()`                 | The option name, `my_plugin_features`. Override it to use another option.                                                                                                                                  |
| `flag_key( $flag )`                   | The key inside the option, `dark-mode`: lowercase, with other characters replaced by dashes.                                                                                                               |
| `constant_name( $flag )`              | The constant, `MY_PLUGIN_FEATURE_DARK_MODE`.                                                                                                                                                               |

With an empty context, the option is `features` and constants start with `FEATURE_`.

Slugs with the same `flag_key()`, such as `beta-search` and `Beta Search`, collide: the first registration stays and the second triggers `_doing_it_wrong()`. Lookups go through `flag_key()` too, so both spellings reach the same flag, but use the registered slug.

## FeatureSelectorSettingsPage

[`inc/Utils/FeatureSelectorSettingsPage.php`](../inc/Utils/FeatureSelectorSettingsPage.php) is an abstract [`AbstractSettingsPage`](abstracts.md#abstractsettingspage) that shows a checkbox for each flag in a `FeatureSelector`. The form posts to `options.php` through the Settings API. A subclass returns the shared selector:

```php
final class MyFeaturesPage extends FeatureSelectorSettingsPage {
    protected function get_selector(): FeatureSelector {
        return MyPlugin::features(); // your shared FeatureSelector
    }
}
```

Load it like any other `Registrable`. With the context `my-plugin`, the page is "My Plugin Features" under Settings, with the menu slug `my-plugin-features`.

- Register flags before `admin_init`, when the page reads the list.
- A flag locked by its constant shows as a disabled checkbox with a note naming the constant. Saving the page keeps its stored value.
- The fields are registered on `admin_init`. The setting is registered on both `admin_init` and `rest_api_init`.
- `render()` checks the capability itself.

## Timer

[`inc/Utils/Timer.php`](../inc/Utils/Timer.php) keeps named timers for one request. A timer can start in one hook and stop in another if both use the same instance, so share it the way you would share a `Cache`.

```php
$timer = new Timer();
$timer->start( 'render' );
$timer->lap( 'render', 'after_query' );
// Later, in another hook with the same instance:
$elapsed = $timer->stop( 'render' );   // seconds, as a float
$all     = $timer->get_all();
```

`get( $label )` returns `null` for an empty or unknown label, and otherwise:

```php
[
    'start'   => 0.0,                      // microtime( true ) at start()
    'end'     => null,                     // microtime( true ) at stop(), null while running
    'elapsed' => 0.0,                      // seconds since start; for a running timer, up to now
    'laps'    => [ 'after_query' => 0.0 ], // seconds since start, by lap name
]
```

`get_all()` returns that shape keyed by label and measures every running timer against the same clock reading.

`start()`, `stop()` and `lap()` call `_doing_it_wrong()` for an empty label, a label that was already started, a timer that never started or one that already stopped. Stopping a stopped timer returns its recorded time. `get()` and `get_all()` never trigger a notice.
