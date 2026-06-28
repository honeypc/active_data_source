# Changelog

All notable changes to `active_data_source` will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Initial gem structure with full DSL, Query Engine, Adapters, Controller, Responders,
  Broadcasting, Testing helpers, TypeScript client, and comprehensive documentation.
- `ActiveDataSource::Resource` — base class with `model`, `serializer`, `policy`,
  `searchable`, `sortable`, `filterable`, `field`, `computed_field`, `relationship`,
  `default_sort`, `default_page_size`, `maximum_page_size`, `default_includes`,
  `allowed_includes`, `allowed_fields`, `allowed_filters`, `allowed_sorts`,
  `allowed_search`, `allowed_groups`, `allowed_aggregates`, `exportable`,
  `importable`, `cacheable`, `broadcastable`, `readonly`.
- `ActiveDataSource::Controller` concern — provides `index`, `show`, `create`,
  `update`, `destroy`, `bulk_update`, `bulk_delete`, `export`, `import`,
  `schema`, `metadata`, `statistics` with zero boilerplate.
- Query AST with immutable nodes for filters, sorts, search, includes, fields,
  groups, aggregates, and pagination.
- 30+ filter operators: `eq`, `neq`, `gt`, `gte`, `lt`, `lte`, `contains`,
  `starts_with`, `ends_with`, `in`, `not_in`, `between`, `null`, `not_null`,
  `blank`, `present`, `true`, `false`, date helpers, and custom scope support.
- Ransack adapter with full operator → predicate mapping including nested associations.
- Pagy and Kaminari pagination adapters.
- Pundit and CanCanCan authorization adapters.
- acts_as_tenant multi-tenancy adapter.
- Searchkick and PgSearch search adapters.
- Blueprinter, jsonapi-serializer, and AMS serializer adapters.
- Turbo Streams and ActionCable broadcasting.
- Schema endpoint (`GET /resource/schema`) for dynamic form generation.
- Standard JSON response envelope with `data`, `meta`, `links`, `included`,
  `aggregates`, and `errors`.
- JSON, JSON:API, and GraphQL Connection responders.
- RSpec matchers: `be_filterable_by`, `be_sortable_by`, `respond_with_meta`, etc.
- TypeScript client with fluent `DataSource` and `QueryBuilder`.
- GitHub Actions CI matrix: Ruby 3.2/3.3/3.4 × Rails 7.1/8.0.
- Full example Rails 8 application in `spec/dummy`.
- Comprehensive documentation suite.

[Unreleased]: https://github.com/active-data-source/active_data_source/compare/HEAD
