# ADR-001: Adapter Pattern

**Status:** Accepted  
**Date:** 2026-06-28

## Context

ActiveDataSource must integrate with many optional libraries (Pagy, Kaminari, Ransack, Pundit, Blueprinter, etc.) without requiring all of them. Different projects use different toolkits and the gem should not force dependencies.

## Decision

All external library integrations are implemented as **adapter modules** under `lib/active_data_source/adapters/`. Each adapter is:

1. A Ruby module with a defined interface (module-level methods)
2. Lazily loaded via `ActiveDataSource.load_adapter(type, name)` only when needed
3. Not required in the root `active_data_source.rb` file
4. Completely replaceable — custom adapters follow the same interface contract

The configuration specifies which adapter to use per category:

```ruby
config.pagination = :pagy   # loads adapters/pagy.rb on demand
```

If an adapter gem is missing, a clear `LoadError` is raised pointing to the missing gem.

## Consequences

**Positive:**
- The gem itself has only one runtime dependency: `railties`
- Projects install only the adapters they need
- Custom adapters are first-class citizens — no special registration needed
- Testing adapters in isolation is trivial

**Negative:**
- Adapter interface contracts must be maintained across versions
- Runtime `LoadError` failures vs. startup validation trade-off (we chose runtime)
