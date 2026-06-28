# frozen_string_literal: true

# Shared resource definitions used across multiple specs.

# A minimal Resource for specs
class UserResource < ActiveDataSource::Resource
  model User

  searchable :name, :email

  sortable    :name, :email, :created_at
  default_sort :created_at, direction: :desc

  filterable  :status, :organization_id, :age
  filterable  :name, operators: %i[eq contains starts_with]

  includable  :organization
  default_includes

  field :id
  field :name
  field :email
  field :status do
    type :select
    options %w[active inactive pending]
    required true
    default "active"
  end
  field :age
  field :created_at

  computed_field :display_name do |record|
    "#{record.name} <#{record.email}>"
  end

  allowed_fields :id, :name, :email, :status, :age, :created_at
  allowed_filters :status, :organization_id, :age, :name
  allowed_sorts :name, :email, :created_at
  allowed_includes :organization
  allowed_groups :status, :organization_id
  allowed_aggregates :count, "avg:age"

  default_page_size 10
  maximum_page_size 100

  exportable
end

class OrganizationResource < ActiveDataSource::Resource
  model Organization

  sortable  :name, :created_at
  filterable :name
  field :id
  field :name
  field :created_at
end
