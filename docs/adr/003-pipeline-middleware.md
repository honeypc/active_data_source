# ADR-003: Pipeline Middleware Pattern

**Status:** Accepted  
**Date:** 2026-06-28

## Context

The query execution needs to apply a series of transformations to an ActiveRecord scope:
policy scope → tenant scope → search → filters → sort → group → aggregates → includes → fields → pagination.

These steps must be:
- Individually skippable (if configuration or context doesn't need them)
- Replaceable (swap out individual steps)
- Testable in isolation
- Consistently ordered

## Decision

The execution is modelled as an **ordered pipeline** in `Query::Pipeline`. Each step is a private method that:
1. Receives a scope and returns a (possibly modified) scope
2. Checks whether the step applies before executing
3. Loads the relevant adapter lazily

The `call` method chains all steps:

```ruby
scope = base_scope
scope = apply_policy_scope(scope, config)
scope = apply_tenant_scope(scope, config)
scope = apply_search(scope, config)
# ...
result = apply_pagination(scope, config)
```

Steps can be no-ops when:
- The adapter is `:none`
- The context has no relevant nodes (e.g. no filters)
- The resource skips authorization

## Consequences

**Positive:**
- Clear, readable execution order
- Each step is independently testable
- New steps can be inserted by subclassing `Pipeline`
- Step failures are isolated and logged without breaking the pipeline

**Negative:**
- Steps cannot currently run in parallel (intentional — AR scopes must chain sequentially)
- Subclassing Pipeline to reorder steps requires overriding the `call` method
