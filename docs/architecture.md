---
sidebar_position: 3
sidebar_label: Architecture
---

# Architecture

A class tells the loader what it is by implementing interfaces, and the loader acts on them. There is no registry, reflection or autowiring: [`Loader::load()`](../inc/Contracts/Traits/Loader.php) loops over a list of class names and checks `instanceof`.

| Piece         | Kind      | Role                                                         |
| ------------- | --------- | ------------------------------------------------------------ |
| `Registrable` | interface | The class has hooks to register.                             |
| `Loader`      | trait     | Creates each class in a list, registers and keeps instances. |
| `Container`   | class     | Holds the instances a loader was told to keep.               |

## The load loop

For each class name, `load()`:

1. skips it if the same name already appeared in this call;
2. creates it with `new $class_name()`, so a loaded class can't have required constructor parameters;
3. calls `register_hooks()` if it is `Registrable`, unless it is also `ConditionallyRegistrable` and `can_register()` returns `false`;
4. stores it in a `Container` under its class name if it is `Shareable`.

```php
foreach ( $classes as $class_name ) {
    if ( isset( $seen[ $class_name ] ) ) {
        continue;
    }
    $seen[ $class_name ] = true;

    $instance = new $class_name();

    if ( $instance instanceof Registrable ) {
        if ( ! $instance instanceof ConditionallyRegistrable || $instance->can_register() ) {
            $instance->register_hooks();
        }
    }

    if ( $instance instanceof Shareable ) {
        $this->container->set( $class_name, $instance );
    }
}
```

The two checks are independent: a class can be both `Registrable` and `Shareable`. A class that is neither is created and dropped, which is enough when its constructor does the work.

Each `load()` call creates a new `Container`, so shared instances belong to the loader that loaded them. Fetch one with `get_shared( $class_name )` on that loader. Calling it before `load()`, or for a class that wasn't loaded as `Shareable`, throws a `RuntimeException`. Instances are stored as they are created, so a constructor running inside `load()` can only fetch classes earlier in the list. A second `load()` on the same loader replaces the container, so give each loader one complete list.

## Modules

[`AbstractModule`](../inc/Contracts/Abstracts/AbstractModule.php) is a `Registrable` that uses the `Loader` trait:

```php
abstract class AbstractModule implements Registrable {
    use Loader;

    abstract protected function get_classes(): array;

    public function register_hooks(): void {
        $this->load( $this->get_classes() );
    }
}
```

So the top-level loader loads modules, and each module loads its own services when its `register_hooks()` runs:

```
Main (uses Loader)
  load([ ContentModule::class, AdminModule::class ])
    ContentModule (AbstractModule: uses Loader, is Registrable)
      register_hooks() -> load([ ArticlePostType::class, GenreTaxonomy::class ])
        ArticlePostType (AbstractPostType: is Registrable)
          register_hooks() -> add_action( 'init', [ $this, 'register' ] )
```

Services a module loads as `Shareable` are fetched from that module's `get_shared()`. This package has no `Main`; the plugin or theme writes it, as in [getting-started.md](getting-started.md#3-bootstrap).

## When hooks fire

`load()` runs `register_hooks()` immediately, but the hooks it adds fire later. The abstracts only add an action during load. The WordPress registration (`register_post_type()`, `add_shortcode()`, REST routes, menus) happens when that action fires: `init`, `rest_api_init`, `admin_menu` and so on. That is why everything can be loaded before `init`. [abstracts.md](abstracts.md) lists the hook each abstract uses.

## Shared instances and singletons

Prefer passing an object through a constructor. When a loaded object has to be reachable from elsewhere:

- `Shareable` with `get_shared()` keeps the instance on the loader that created it. `ComponentLoader` and `TemplateLoader` subclasses are usually shared this way.
- The `Singleton` trait gives global `ClassName::get_instance()` access and blocks cloning and unserializing. Keep it for the plugin or theme's `Main`. A class and its subclasses share one stored instance, so don't call `get_instance()` on a subclass.
