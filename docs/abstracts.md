---
sidebar_position: 5
sidebar_label: Abstracts
---

# Abstracts

Each class in [`inc/Contracts/Abstracts/`](../inc/Contracts/Abstracts/) wraps one WordPress registration. Most follow the same pattern: `register_hooks()` adds one action, and the registration runs when that action fires. A subclass implements the abstract methods and overrides the defaults it needs to change.

| Abstract                   | Registers on                                                | Implement                                                                                            |
| -------------------------- | ----------------------------------------------------------- | ---------------------------------------------------------------------------------------------------- |
| `AbstractModule`           | none; loads its classes in `register_hooks()`               | `get_classes()`                                                                                      |
| `AbstractPostType`         | `init`                                                      | `get_slug()`, `get_singular_label()`, `get_plural_label()`                                           |
| `AbstractTaxonomy`         | `init`                                                      | `get_slug()`, `get_object_types()`, `get_singular_label()`, `get_plural_label()`                     |
| `AbstractBlock`            | `init`                                                      | `get_name()`, `render()`                                                                             |
| `AbstractShortcode`        | `init`                                                      | `get_tag()`, `render()`                                                                              |
| `AbstractRESTController`   | `rest_api_init`                                             | `register_routes()`, and set `$namespace`                                                            |
| `AbstractSettingsPage`     | `admin_menu`, `admin_init`, `rest_api_init`                 | `get_slug()`, `get_page_title()`, `get_menu_title()`, `get_settings()`, `render()`                   |
| `AbstractAdminPage`        | `admin_menu`                                                | `get_slug()`, `get_page_title()`, `get_menu_title()`, `render()`                                     |
| `AbstractUserRole`         | `admin_init`                                                | `get_slug()`, `get_display_name()`, `get_capabilities()`, `get_version()`                            |
| `AbstractFeature`          | none; gates the subclass's own hooks                        | `get_slug()`, `get_feature_registry()`, `register_hooks()`                                           |
| `AbstractAbility`          | none; registered by an `AbstractAbilityRegistrar`           | `name()`, `label()`, `description()`, `category()`, `input_schema()`, `output_schema()`, `execute()` |
| `AbstractAbilityRegistrar` | `wp_abilities_api_categories_init`, `wp_abilities_api_init` | `category_slug()`, `category_description()`, `abilities()`                                           |

## AbstractModule

[`AbstractModule.php`](../inc/Contracts/Abstracts/AbstractModule.php) is a `Registrable` that uses the `Loader` trait; its `register_hooks()` calls `load( $this->get_classes() )`. See [architecture.md](architecture.md#modules).

```php
final class ContentModule extends AbstractModule {
    protected function get_classes(): array {
        return [ ArticlePostType::class, GenreTaxonomy::class ];
    }
}
```

## AbstractPostType

[`AbstractPostType.php`](../inc/Contracts/Abstracts/AbstractPostType.php) builds the `register_post_type()` arguments and registers on `init`. `get_slug()` is static.

```php
final class ArticlePostType extends AbstractPostType {
    public static function get_slug(): string    { return 'article'; }
    public function get_singular_label(): string { return __( 'Article', 'my-plugin' ); }
    public function get_plural_label(): string   { return __( 'Articles', 'my-plugin' ); }
}
```

The defaults give a public post type with an archive, in REST and in the admin menu, and not in nav menus (`show_in_nav_menus` is `false`). Override these methods to change them:

| Override                     | Default                                                | Use it to                                                                             |
| ---------------------------- | ------------------------------------------------------ | ------------------------------------------------------------------------------------- |
| `get_editor_supports()`      | `title, editor, author, thumbnail, excerpt, revisions` | add or remove editor features.                                                        |
| `get_supported_taxonomies()` | `[]`                                                   | attach taxonomies with `register_taxonomy_for_object_type()`.                         |
| `is_hierarchical()`          | `false`                                                | make it page-like.                                                                    |
| `get_menu_position()`        | `null`                                                 | place it in the admin menu.                                                           |
| `get_menu_icon()`            | `null`, the WordPress default icon                     | set a Dashicons class, a base64 SVG, a URL or `'none'`.                               |
| `get_labels()`               | `name` and `singular_name`                             | supply the full label set.                                                            |
| `get_custom_options()`       | `[]`                                                   | merge in any other `register_post_type()` argument, including overrides of the above. |
| `get_options()`              | the assembled array                                    | replace the whole argument array.                                                     |
| `after_register()`           | no-op                                                  | run code after registration, such as a rewrite flush check.                           |

## AbstractTaxonomy

[`AbstractTaxonomy.php`](../inc/Contracts/Abstracts/AbstractTaxonomy.php) registers on `init`. `get_slug()` and `get_object_types()` are static.

```php
final class GenreTaxonomy extends AbstractTaxonomy {
    public static function get_slug(): string        { return 'genre'; }
    public static function get_object_types(): array { return [ 'article' ]; }
    public function get_singular_label(): string     { return __( 'Genre', 'my-plugin' ); }
    public function get_plural_label(): string       { return __( 'Genres', 'my-plugin' ); }
}
```

It has the post type's `is_hierarchical()`, `get_labels()`, `get_custom_options()`, `get_options()` and `after_register()`. `public`, `show_admin_column`, `show_in_rest` and `query_var` default to `true`.

A taxonomy can be attached from either side: the post type's `get_supported_taxonomies()` or the taxonomy's `get_object_types()`. Pick one per project.

## AbstractBlock

[`AbstractBlock.php`](../inc/Contracts/Abstracts/AbstractBlock.php) registers a dynamic, server-rendered block on `init`. `get_name()` is static and namespaced, such as `my-plugin/hero`. Your `render( array $attributes, string $content, \WP_Block $block ): string` is always the `render_callback`.

If `get_block_dir()` returns a directory that contains `block.json`, the block is registered from that directory with `get_block_args()`. Otherwise, including the default `null` and a build directory that doesn't exist yet, it is registered by name with `get_block_args()`.

```php
final class HeroBlock extends AbstractBlock {
    public static function get_name(): string { return 'my-plugin/hero'; }

    protected function get_block_dir(): ?string {
        return MY_PLUGIN_PATH . 'build/hero';
    }

    public function render( array $attributes, string $content, \WP_Block $block ): string {
        return sprintf( '<section class="hero">%s</section>', esc_html( $attributes['title'] ?? '' ) );
    }
}
```

For static blocks with no server render, use `AssetLoader::register_block_manifest()` instead. See [loaders.md](loaders.md#assetloader).

## AbstractShortcode

[`AbstractShortcode.php`](../inc/Contracts/Abstracts/AbstractShortcode.php) registers on `init`. `get_tag()` is static. `shortcode_callback()` merges the attributes with `default_atts()` through `shortcode_atts()` and passes them to the protected `render( array $atts, ?string $content ): string`.

```php
final class ButtonShortcode extends AbstractShortcode {
    public static function get_tag(): string { return 'button'; }

    protected function default_atts(): array {
        return [ 'href' => '#', 'label' => 'Click' ];
    }

    protected function render( array $atts, ?string $content ): string {
        return sprintf(
            '<a class="btn" href="%s">%s</a>',
            esc_url( $atts['href'] ),
            esc_html( $atts['label'] )
        );
    }
}
```

The base doesn't sanitize or escape attributes; `render()` escapes its own output.

## AbstractRESTController

[`AbstractRESTController.php`](../inc/Contracts/Abstracts/AbstractRESTController.php) extends core's `WP_REST_Controller` and calls `register_routes()` on `rest_api_init`. `$namespace` defaults to an empty string, so set it, and `$version` is `'1'`.

```php
final class ArticlesController extends AbstractRESTController {
    protected $namespace = 'my-plugin';

    public function register_routes(): void {
        register_rest_route(
            "{$this->namespace}/v{$this->version}",
            '/articles',
            [
                'methods'             => 'GET',
                'callback'            => [ $this, 'get_items' ],
                'permission_callback' => [ $this, 'get_items_permissions_check' ],
            ]
        );
    }
}
```

The core controller's methods, such as `get_items_permissions_check()` and the schema helpers, are available to override.

The base `register_routes()` is not abstract. It throws a `LogicException` naming your class, so a missing override fails when `rest_api_init` fires, not when the class loads.

## AbstractAdminPage

[`AbstractAdminPage.php`](../inc/Contracts/Abstracts/AbstractAdminPage.php) adds a menu page on `admin_menu`. `get_slug()` is static. `get_parent_slug()` returns `null`, a top-level page; return a parent slug for a submenu. `get_capability()` defaults to `manage_options`, and `get_icon()` and `get_position()` can be overridden.

```php
final class DashboardPage extends AbstractAdminPage {
    public static function get_slug(): string { return 'my-plugin'; }
    protected function get_page_title(): string { return __( 'My Plugin', 'my-plugin' ); }
    protected function get_menu_title(): string { return __( 'My Plugin', 'my-plugin' ); }
    public function render(): void {
        echo '<div class="wrap"><h1>', esc_html( get_admin_page_title() ), '</h1></div>';
    }
}
```

`render()` escapes everything it prints.

## AbstractSettingsPage

[`AbstractSettingsPage.php`](../inc/Contracts/Abstracts/AbstractSettingsPage.php) is a separate class with the same menu methods as `AbstractAdminPage`, plus the Settings API. It hooks `admin_menu` for the page, and `admin_init` and `rest_api_init` for the settings, so settings with `show_in_rest` are registered for REST requests too.

`get_settings()` returns `option_name => register_setting() args`, and each entry is registered in `get_option_group()`, which defaults to the page slug, as does `get_menu_slug()`. The base filters `option_page_capability_{group}` to return `get_capability()`, so a page that lowers the capability from `manage_options` can still save through `options.php`.

`get_parent_slug()` defaults to `'options-general.php'`, a submenu under Settings. Return `null` for a top-level page.

```php
final class SettingsPage extends AbstractSettingsPage {
    public static function get_slug(): string { return 'my-plugin-settings'; }
    protected function get_page_title(): string { return __( 'Settings', 'my-plugin' ); }
    protected function get_menu_title(): string { return __( 'Settings', 'my-plugin' ); }

    protected function get_settings(): array {
        return [
            'my_plugin_api_key' => [
                'type'              => 'string',
                'sanitize_callback' => 'sanitize_text_field',
                'show_in_rest'      => false,
            ],
        ];
    }

    public function render(): void { /* settings_fields() + do_settings_sections() + form */ }
}
```

## AbstractUserRole

[`AbstractUserRole.php`](../inc/Contracts/Abstracts/AbstractUserRole.php) keeps a custom role in step with its code. `add_role()` does nothing when the role already exists, so the base stores a version in the `{slug}_role_version` option. On `admin_init`, when `get_version()` is higher than the stored version, it removes the role, adds it with the current capabilities and stores the new version. Change the capabilities and increment `get_version()`.

```php
final class EditorPlusRole extends AbstractUserRole {
    public static function get_slug(): string { return 'editor_plus'; }
    protected function get_display_name(): string { return 'Editor Plus'; }
    protected function get_version(): int { return 2; }   // bump when caps change
    protected function get_capabilities(): array {
        return [ 'read' => true, 'edit_posts' => true, 'manage_categories' => true ];
    }
}
```

The update waits for the next wp-admin request. To have the role on activation, also run your role code from the activation hook. `remove_role()` removes the role and deletes the version option; call it from your uninstall code.

## AbstractFeature

[`AbstractFeature.php`](../inc/Contracts/Abstracts/AbstractFeature.php) puts the subclass's own hooks behind a [`FeatureSelector`](utilities.md#featureselector) flag. It implements `ConditionallyRegistrable`:

- The constructor runs even when the flag is off, and registers the slug, name and description with the registry, so the flag shows on the settings page.
- `can_register()` returns the registry's `is_enabled( $slug )`, so the subclass's `register_hooks()` only runs when the flag is on.

`get_name()` defaults to the title-cased slug (`author-bio` becomes `Author Bio`) and `get_description()` to an empty string. Every feature in a project should share one registry, usually through a small base class:

```php
abstract class Feature extends AbstractFeature {
    protected function get_feature_registry(): FeatureSelector {
        return MyPlugin::feature_selector(); // the shared instance
    }
}

final class AuthorBio extends Feature {
    protected function get_slug(): string { return 'author-bio'; }
    protected function get_description(): string {
        return __( 'Show an author bio box beneath each post.', 'my-plugin' );
    }

    public function register_hooks(): void {          // runs only when the flag is on
        add_filter( 'the_content', [ $this, 'append_bio' ] );
    }
}
```

## AbstractAbility

[`AbstractAbility.php`](../inc/Contracts/Abstracts/AbstractAbility.php) describes one Abilities API ability (WordPress 6.9+), and `args()` turns it into the array `wp_register_ability()` takes. It is not `Registrable`: abilities can only be registered inside the API's init action, so a registrar does that.

Implement `name()` (the full `my-plugin/do-thing` identifier), `label()`, `description()`, `category()` (a category slug the registrar registers), `input_schema()` and `output_schema()` (JSON Schema arrays; `[]` leaves the key out) and `execute( mixed $input ): mixed`.

- `permission( mixed $input = null )` defaults to `current_user_can( 'manage_options' )`.
- `meta()` defaults to `[]`, which keeps the API defaults: not shown in REST, no MCP flag.

Both callbacks in `args()` give `$input` a default, because core calls them with no arguments when the ability has no input schema.

## AbstractAbilityRegistrar

[`AbstractAbilityRegistrar.php`](../inc/Contracts/Abstracts/AbstractAbilityRegistrar.php) registers its category on `wp_abilities_api_categories_init` and its abilities on `wp_abilities_api_init`, the only actions where core allows those calls. Before 6.9 those actions never fire, so the registrar does nothing.

Implement `category_slug()`, `category_description()` (core rejects a category without one) and `abilities()`, which returns `AbstractAbility[]`. `category_label()` defaults to the title-cased slug, and `before_register()` runs once before the abilities register. A registrar skips the category when it already exists, so several registrars can share one.

```php
abstract class Ability extends AbstractAbility {
    protected function category(): string { return 'my-plugin'; }
}

final class SiteSummary extends Ability {
    public function name(): string { return 'my-plugin/site-summary'; }
    protected function label(): string { return 'Site Summary'; }
    protected function description(): string {
        return 'Returns published post counts for the site.';
    }
    protected function input_schema(): array { return []; }
    protected function output_schema(): array { return [ 'type' => 'object' ]; }

    public function execute( mixed $input ): mixed {
        return [ 'posts' => (int) wp_count_posts()->publish ];
    }
}

final class Registrar extends AbstractAbilityRegistrar {
    protected function category_slug(): string { return 'my-plugin'; }
    protected function category_description(): string {
        return 'Read-only insights about the site.';
    }
    protected function abilities(): array { return [ new SiteSummary() ]; }
}
```

Load `Registrar` like any other `Registrable`. `wp_get_ability( 'my-plugin/site-summary' )` then returns the ability, and only administrators pass its default permission check.
