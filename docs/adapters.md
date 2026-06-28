# Adapter Guide

ActiveDataSource uses an adapter pattern for all external integrations. Every adapter is optional — only load what your project needs.

---

## Configuration

```ruby
ActiveDataSource.configure do |config|
  config.pagination    = :pagy
  config.search        = :ransack
  config.authorization = :pundit
  config.serializer    = :blueprinter
  config.multi_tenancy = :acts_as_tenant
end
```

---

## Pagination Adapters

### Pagy (recommended)

```ruby
# Gemfile
gem "pagy"

# config/initializers/active_data_source.rb
config.pagination = :pagy
```

Pagy is the fastest pagination library for Rails. ADS uses the backend-only API — no controller helpers needed.

### Kaminari

```ruby
gem "kaminari"
config.pagination = :kaminari
```

### WillPaginate

```ruby
gem "will_paginate"
config.pagination = :will_paginate
```

---

## Search Adapters

### Ransack (default)

```ruby
gem "ransack"
config.search = :ransack
```

Ransack handles both **filtering** and **search** in the default setup. All ADS operators are mapped to Ransack predicates automatically.

**Custom operator mapping:**

```ruby
# Add a custom Ransack predicate mapping
ActiveDataSource::Adapters::Ransack.register_operator(:fuzzy, "_matches_any")
```

### Searchkick (Elasticsearch/OpenSearch)

```ruby
gem "searchkick"
config.search = :searchkick
```

Searchkick handles the `search=` term via Elasticsearch. Filters are still applied via Ransack/ActiveRecord.

Your model must call `searchkick`:

```ruby
class User < ApplicationRecord
  searchkick text_middle: [:name, :email]
end
```

### PgSearch (PostgreSQL full-text)

```ruby
gem "pg_search"
config.search = :pg_search
```

PgSearch uses PostgreSQL's `tsvector` / `tsquery`. Your model should define a `pg_search_scope`:

```ruby
class User < ApplicationRecord
  include PgSearch::Model
  pg_search_scope :search_by_term,
    against: [:name, :email],
    using: { tsearch: { prefix: true } }
end
```

---

## Authorization Adapters

### Pundit

```ruby
gem "pundit"
config.authorization = :pundit
```

ADS automatically calls `policy_scope` for `index` and `authorize` for `show`, `create`, `update`, `destroy`.

Your policies should be standard Pundit policies:

```ruby
class UserPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      if user.admin?
        scope.all
      else
        scope.where(organization_id: user.organization_id)
      end
    end
  end

  def show?   = true
  def create? = user.admin?
  def update? = user.admin? || record.id == user.id
  def destroy? = user.admin?
end
```

### CanCanCan

```ruby
gem "cancancan"
config.authorization = :cancancan
```

ADS uses `accessible_by` for collection scoping and `ability.can?` for record authorization.

---

## Multi-Tenancy Adapters

### acts_as_tenant

```ruby
gem "acts_as_tenant"
config.multi_tenancy = :acts_as_tenant
```

ADS checks `ActsAsTenant.current_tenant` and skips scoping if it's already set (e.g. by your controller concern). If a tenant is passed in the query context, it applies it explicitly.

Your model:
```ruby
class User < ApplicationRecord
  acts_as_tenant :organization
end
```

---

## Serialization Adapters

### Blueprinter (recommended)

```ruby
gem "blueprinter"
config.serializer = :blueprinter
```

```ruby
class UserSerializer < Blueprinter::Base
  identifier :id
  fields :name, :email, :status, :created_at

  association :organization, blueprint: OrganizationSerializer
end
```

In the resource:
```ruby
serializer UserSerializer
```

### jsonapi-serializer

```ruby
gem "jsonapi-serializer"
config.serializer = :jsonapi_serializer
```

```ruby
class UserSerializer
  include JSONAPI::Serializer
  attributes :name, :email, :status
  belongs_to :organization
end
```

### ActiveModelSerializer (AMS)

```ruby
gem "active_model_serializers"
config.serializer = :active_model_serializer
```

---

## Custom Adapters

You can write a custom adapter for any category. Adapters are plain Ruby modules with a defined interface.

**Custom Pagination Adapter:**

```ruby
module MyCustomPaginator
  def self.paginate(scope, page:, per_page:)
    offset  = (page - 1) * per_page
    records = scope.offset(offset).limit(per_page)
    total   = scope.count(:all)

    {
      records: records,
      meta: {
        page:     page,
        per_page: per_page,
        total:    total,
        pages:    (total.to_f / per_page).ceil
      }
    }
  end
end

# Register it
ActiveDataSource.configure do |config|
  config.pagination = :my_custom_paginator
end

# Place in lib/active_data_source/adapters/my_custom_paginator.rb
```

**Custom Search Adapter:**

```ruby
module Meilisearch
  def self.apply_search(scope, search_node, resource)
    # ... Meilisearch search implementation
    ids = MeiliSearch::Client.new(ENV["MEILISEARCH_HOST"], ENV["MEILISEARCH_KEY"])
                              .index(resource.resource_name)
                              .search(search_node.term)["hits"].map { |h| h["id"] }
    scope.where(id: ids)
  end

  def self.apply_filters(scope, filters, resource)
    require_relative "ransack"
    ActiveDataSource::Adapters::Ransack.apply_filters(scope, filters, resource)
  end
end
```
