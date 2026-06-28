# frozen_string_literal: true

class UserResource < ActiveDataSource::Resource
  model User

  # Search
  searchable :name, :email

  # Sorting
  sortable    :name, :email, :status, :role, :age, :created_at
  default_sort :created_at, direction: :desc

  # Filtering
  filterable :status, :role, :organization_id
  filterable :age, operators: %i[gt gte lt lte between]
  filterable :name, :email, operators: %i[eq contains starts_with ends_with]
  filterable :created_at, operators: %i[gt gte lt lte between today this_week this_month]

  # Associations
  includable  :organization, :roles
  default_includes
  allowed_includes :organization, :roles

  # Serializer
  serializer UserSerializer

  # Pundit policy
  # policy UserPolicy

  # Fields
  field :id
  field :name do
    type     :string
    required true
  end
  field :email do
    type     :string
    required true
  end
  field :status do
    type    :select
    options User.statuses.keys
    required true
    default "active"
  end
  field :role do
    type    :select
    options User.roles.keys
    required true
    default "member"
  end
  field :age do
    type :integer
  end
  field :created_at, read_only: true
  field :updated_at, read_only: true

  computed_field :display_name do |record|
    record.display_name
  end

  # Relations
  belongs_to :organization, resource: OrganizationResource

  # Pagination
  default_page_size 25
  maximum_page_size 100

  # Groups & aggregates
  allowed_groups :status, :role, :organization_id
  allowed_aggregates :count, "avg:age"

  # Allowed lists
  allowed_filters :status, :role, :organization_id, :age, :name, :email, :created_at
  allowed_sorts   :name, :email, :status, :role, :age, :created_at
  allowed_fields  :id, :name, :email, :status, :role, :age, :display_name, :created_at, :updated_at

  # Features
  exportable
  broadcastable
end
