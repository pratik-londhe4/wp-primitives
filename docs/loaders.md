---
sidebar_position: 6
sidebar_label: Loaders
---

# Loaders

- `AssetLoader` registers scripts, styles, script modules and block manifests, reading build metadata from `*.asset.php` files.
- `ComponentLoader` renders PHP component partials and enqueues their CSS and JS.
- `TemplateLoader` renders template parts that a theme can override.

These are concrete classes, and none is `Registrable`. A consumer usually extends one, marks the subclass `Shareable` and fetches it with `get_shared()`, so a request uses one instance.

## Theme overrides

`ComponentLoader` and `TemplateLoader` look for a file in the child theme, then the parent theme, then the package that owns the loader. They skip the layers the package itself lives in:

| The package is   | Layers searched, first match wins |
| ---------------- | --------------------------------- |
| a plugin         | child theme, parent theme, plugin |
| the parent theme | child theme, parent theme         |
| the child theme  | child theme                       |

The child theme layer only exists when a child theme is active. `ComponentLoader` decides by comparing its base directory with `get_stylesheet_directory()` and `get_template_directory()`; `TemplateLoader` checks whether its template directory starts with either.

## AssetLoader

[`inc/AssetLoader.php`](../inc/AssetLoader.php)

```php
new AssetLoader( $base_dir, $base_url, $assets_dir );
```

- `$base_dir`: filesystem root of the plugin or theme.
- `$base_url`: the matching URL.
- `$assets_dir`: the build directory relative to `$base_dir`, without surrounding slashes, such as `build`.

Assets are named by their path under `$assets_dir` without the extension: `register_script( 'my-app', 'app' )` looks for `<base_dir>/<assets_dir>/app.js`. Subdirectories are allowed, `..` is not, and an extension can't start with a dot or contain a slash.

`get_base_dir()` returns the trailing-slashed base directory and `get_assets_dir()` the assets directory. `handle( $name )` prefixes `$name` with `static::HANDLE_PREFIX` (`wp-primitives-`); override the constant in a subclass to use your own prefix.

| Method                                                                              | Registers                                                                                                                                             | Returns                                                                                       |
| ----------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------- |
| `register_script( $handle, $filename, $deps = [], $ver = null, $in_footer = true )` | a script                                                                                                                                              | `wp_register_script()`'s result, or `false` if the file is missing                            |
| `register_style( $handle, $filename, $deps = [], $ver = null, $media = 'all' )`     | a stylesheet                                                                                                                                          | `wp_register_style()`'s result, or `false` if the file is missing                             |
| `register_script_module( $handle, $filename, $deps = [], $ver = null )`             | a script module                                                                                                                                       | `false` if the file is missing, otherwise `true` (`wp_register_script_module()` returns void) |
| `register_block_manifest( $block_path, $manifest_file )`                            | every block in a manifest with `wp_register_block_types_from_metadata_collection()` on WordPress 6.8+, or each block's own `block.json` on 6.5 to 6.7 | `void`                                                                                        |
| `has_asset( $filename, $extension )`                                                | nothing                                                                                                                                               | whether the file exists under the assets directory                                            |

`register_block_manifest()` takes both paths relative to `$base_dir`, such as `build/blocks` and `build/blocks-manifest.php`, and calls `_doing_it_wrong()` if the manifest is missing.

These methods only register. Enqueue the handle with `wp_enqueue_script()` or `wp_enqueue_style()`; `ComponentLoader` does this for component assets.

For each registration:

1. If the asset file is missing, it calls `_doing_it_wrong()` and returns `false`.
2. It reads dependencies and version from `app.asset.php`, which `@wordpress/scripts` writes next to `app.js`. The file is optional; if it doesn't return an array, it calls `_doing_it_wrong()` and carries on.
3. Without a version from the manifest, it uses the asset's `filemtime()`.

A non-empty `$deps` or a non-null `$ver` replaces the manifest's value.

```php
$assets = new AssetLoader( MY_PLUGIN_PATH, MY_PLUGIN_URL, 'build' );
add_action( 'wp_enqueue_scripts', function () use ( $assets ) {
    $assets->register_script( 'my-app', 'app' );   // deps and version from build/app.asset.php
    wp_enqueue_script( 'my-app' );
} );
```

## ComponentLoader

[`inc/ComponentLoader.php`](../inc/ComponentLoader.php) renders components: a PHP file plus optional built CSS and JS. `render( 'Button', [ 'label' => 'Go' ] )` finds `Button/Button.php` across the [theme layers](#theme-overrides), includes it and, by default, registers and enqueues its stylesheet and script.

| File   | Default path                                  |
| ------ | --------------------------------------------- |
| PHP    | `<base_dir>/src/components/{Name}/{Name}.php` |
| Style  | `<assets_dir>/css/components/{Name}.css`      |
| Script | `<assets_dir>/js/components/{Name}.js`        |

Override the `$php_dir`, `$style_dir` and `$script_dir` properties to change the directories.

A subclass sets the context, which prefixes its hooks and asset handles, and provides an `AssetLoader`:

```php
final class Components extends ComponentLoader implements Shareable {
    public function __construct() {
        parent::__construct( new AssetLoader( MY_PLUGIN_PATH, MY_PLUGIN_URL, 'build' ) );
    }
    protected function get_context(): string { return 'my-plugin'; }
}
```

Instead of passing the `AssetLoader` to the constructor, you can override `get_asset_loader()`, which suits a subclass the `Loader` creates without arguments. With neither, the first render throws a `RuntimeException`.

```php
$components->render( 'Button', [ 'label' => 'Go' ] );          // echo
$html = $components->get( 'Button', [ 'label' => 'Go' ] );     // return as a string
```

The third argument, `$options`:

- `script`, `style` (default `true`): enqueue that asset. Override `get_enqueue_settings()` to change the defaults for every render.
- `allow_override` (default `true`): when `false`, only the package's own directory is searched.

The component file sees `$args`, `$name` and the resolved `$options`, but not `$this`: it is included from a private static method. Pass `$options` on to nested `render()` calls.

- A component name must match `^[A-Za-z0-9_-]+$` and be at most 128 characters, so it can't point outside the components directory.
- Assets follow the same theme layers as the PHP file, so a child theme can override only `css/components/Button.css`.
- Resolved components and theme layers are cached per instance. Call `clear_cache()` after `switch_theme()` or `switch_to_blog()` on a long-lived instance.
- A component that can't be found triggers `_doing_it_wrong()` and renders nothing.
- An exception thrown inside the component reaches the caller. `get()` closes its output buffer before rethrowing.

With the context `my-plugin`:

| Hook                                 | Type   | Arguments                                |
| ------------------------------------ | ------ | ---------------------------------------- |
| `my-plugin/component_before_render`  | action | `$name, $args, $context`                 |
| `my-plugin/component_after_render`   | action | `$name, $args, $context`                 |
| `my-plugin/component_should_enqueue` | filter | `$enqueue, $name, $asset_type, $context` |
| `my-plugin/component_asset_handle`   | filter | `$handle, $name, $asset_type, $context`  |

`$asset_type` is `style` or `script`. Return a boolean from the enqueue filter and a string from the handle filter.

## TemplateLoader

[`inc/TemplateLoader.php`](../inc/TemplateLoader.php) renders template parts through WordPress's `load_template()`, so `$post`, `$wp_query` and the other template globals are available, as in a theme template.

```php
// Templates in the plugin; a theme overrides them in my-theme/my-plugin/.
final class Templates extends TemplateLoader implements Shareable {
    public function __construct() {
        parent::__construct( 'my_plugin', MY_PLUGIN_PATH . 'templates', 'my-plugin' );
    }
}
```

The constructor takes:

- `$hook_prefix`: prefix for every hook this loader fires, usually the package slug in snake_case.
- `$template_dir`: absolute path to the package's templates.
- `$template_theme_dir`: the directory a theme overrides into; `my-plugin` means `my-theme/my-plugin/{slug}.php`.
- `$hook_separator`: between the prefix and the hook name, `/` by default.

```php
$templates->render( 'content', 'card', [ 'title' => 'Hello' ] );      // echo
$html = $templates->get( 'content', 'card', [ 'title' => 'Hello' ] ); // string
$path = $templates->locate( 'content', 'card' );                      // path or false
```

It looks for `{slug}-{name}.php`, then `{slug}.php`. The file name is the outer loop, so `content-card.php` in the plugin wins over `content.php` in the theme, as with core's `locate_template()`.

- Each path segment goes through `sanitize_file_name()`, and empty and `..` segments are dropped.
- Located paths are cached per instance. The cache key includes the search paths, so a theme switch doesn't return a stale path. `clear_cache()` empties the cache.
- A missing template is not an error: `render()` prints nothing and `locate()` returns `false`.
- An exception thrown inside the template reaches the caller, as with components.

With the prefix `my_plugin`:

| Hook                                 | Type   | Arguments and return value                                         |
| ------------------------------------ | ------ | ------------------------------------------------------------------ |
| `my_plugin/get_template_part_{slug}` | action | `$slug, $name, $args`                                              |
| `my_plugin/template_file_names`      | filter | `array $templates, $slug, $name`; return candidate file names      |
| `my_plugin/template_args`            | filter | `array $args, $slug, $name`; return the arguments for the template |
| `my_plugin/template_paths`           | filter | `array $paths`; return paths keyed by priority, lower first        |
| `my_plugin/located_template`         | filter | `$located, array $templates`; return a path or `false`             |

The action and `template_args` only run in `render()` and `get()`. The default paths have priorities 1 (child theme), 10 (parent theme) and 100 (package), so a filter can add a layer between them.

Use a component for a self-contained piece of UI with its own CSS and JS, such as a button or a card. Use a template part for theme markup that relies on the main query and should be overridable like the rest of the theme.
