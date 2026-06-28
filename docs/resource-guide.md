# Resource Guide

A **Resource** is the central definition class in ActiveDataSource. You subclass `ActiveDataSource::Resource` once per domain model and declare all its capabilities in one place.

---

## Minimal Resource

```ruby
class UserResource < ActiveDataSource::Resource
  model User
end
```

This gives you a working `index`, `show`, `create`, `update`, and `destroy` — with no filtering, sorting, or auth configured yet.

---

## Full DSL Reference

### `model`

Associates an ActiveRecord model with the resource. Inferred automatically from the class name if omitted (e.g. `UserResource` → `User`).

```ruby
model User
```

### `searchable`

Declare fields for full-text search via the `search=` parameter.

```ruby
searchable :name, :email, :bio
```

### `sortable`

Declare fields that can be used with the `sort=` parameter.

```ruby
sortable :name, :created_at, :email
```

### `default_sort`

Apply a sort when no `sort=` parameter is present.

```ruby
default_sort :created_at, direction: :desc
```

### `filterable`

Declare filterable fields with optional operator restrictions.

```ruby
filterable :status, :organization_id
filterable :age, operators: [:gt, :lt, :between]
```

### `allowed_filters`

Explicitly set the filter allowlist (overrides auto-built list from `filterable`).

```ruby
allowed_filters :status, :organization_id, :age
```

### `includable` / `allowed_includes`

Declare associations that clients may request via `include=`.

```ruby
includable     :organization, :roles
allowed_includes :organization, :roles
```

### `default_includes`

Always include these associations in every query.

```ruby
default_includes :organization
```

### `field`

Declare a field with optional metadata for the schema endpoint.

```ruby
field :id
field :name
field :email

field :status do
  type    :select
  options User.statuses.keys
  required true
  default "active"
  description "User account status"
end
```

### `computed_field`

A field backed by a Ruby callable instead of a database column.

```ruby
computed_field :display_name do |record|
  "#{record.first_name} #{record.last_name}"
end
```

### `allowed_fields`

Restrict which fields clients may request via `fields=`.

```ruby
allowed_fields :id, :name, :email, :status, :created_at
```

### `belongs_to` / `has_many` / `has_one`

Declare relationships for JSON:API output and schema introspection.

```ruby
belongs_to :organization, resource: OrganizationResource
has_many   :roles,        resource: RoleResource
has_one    :profile,      resource: ProfileResource
```

### `serializer`

Set the serializer class.

```ruby
serializer UserSerializer  # Blueprinter view class, JSONAPI::Serializer, AMS, etc.
```

### `policy`

Set the Pundit policy class (inferred as `#{ModelName}Policy` if omitted).

```ruby
policy UserPolicy
```

### `skip_authorization!`

Disable authorization for this resource entirely.

```ruby
skip_authorization!
```

### `attribute_permission`

Declare role-based read/write permissions per attribute.

```ruby
attribute_permission :salary do
  readable_by :admin, :hr
  writable_by :hr
end
```

### `default_page_size` / `maximum_page_size`

Override global pagination limits for this resource.

```ruby
default_page_size 10
maximum_page_size 100
```

### `allowed_groups`

Declare fields that clients may use with the `group=` parameter.

```ruby
allowed_groups :status, :organization_id
```

### `allowed_aggregates`

Declare permitted aggregate functions.

```ruby
allowed_aggregates :count, "sum:salary", "avg:age"
```

### `exportable`

Enable the `export` action (CSV download).

```ruby
exportable
```

### `importable`

Enable the `import` action.

```ruby
importable
```

### `cacheable`

Enable HTTP response caching.

```ruby
cacheable 5.minutes
```

### `broadcastable`

Broadcast create/update/destroy events via Turbo Streams or ActionCable.

```ruby
broadcastable
broadcastable channel: "users_global"
```

### `readonly`

Disable all mutation actions (create/update/destroy).

```ruby
readonly
```

---

## Inheritance

Resources support inheritance. Common configuration can live in a base resource:

```ruby
class ApplicationResource < ActiveDataSource::Resource
  default_page_size 25
  maximum_page_size 200
end

class UserResource < ApplicationResource
  model User
  searchable :name, :email
  # ... rest of DSL
end
```

---

## Schema Introspection

Every resource exposes its configuration as a schema hash:

```ruby
UserResource.schema
# => {
#   resource: "UserResource",
#   fields: [...],
#   filterable: [:status, :organization_id],
#   sortable: [:name, :created_at],
#   ...
# }
```

This is served at `GET /users/schema` for dynamic form generation.
