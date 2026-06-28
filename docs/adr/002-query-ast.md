# ADR-002: Immutable Query AST

**Status:** Accepted  
**Date:** 2026-06-28

## Context

The query pipeline needs to transform request parameters into database queries. We need a representation that is:
- Easy to test in isolation (parse once, validate, then execute)
- Adapter-agnostic (same AST used by Ransack, Searchkick, PgSearch)
- Safe to share across threads (no mutable state)
- Introspectable for logging, caching, and debugging

## Decision

All parsers produce **immutable AST node values** using Ruby 3.2+'s `Data.define`. The nodes are:

```
FilterNode     — field, operator, value, path
SortNode       — field, direction
SearchNode     — term, fields
IncludeNode    — associations
FieldNode      — fields
GroupNode      — fields
AggregateNode  — function, field
PaginationNode — page, per_page, cursor, strategy
```

These nodes are assembled into a `Query::Context` value object. Adapters consume nodes and produce ActiveRecord scopes.

The separation means:
- A `FilterNode(:status, :eq, "active")` can be applied by Ransack (`status_eq=active`) or by raw SQL (`WHERE status = 'active'`)
- The same `Context` can be replayed for caching keys
- Tests can verify parse results without database access

## Consequences

**Positive:**
- Adapter-agnostic representation
- Trivially testable — instantiate nodes directly in specs
- Immutability prevents accidental mutation across middleware steps
- AST can be serialized to JSON for caching or audit logs

**Negative:**
- `Data.define` requires Ruby 3.2+ (acceptable per gem requirements)
- Additional allocation vs. direct AR chain manipulation (negligible at runtime)
