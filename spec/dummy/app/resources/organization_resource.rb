# frozen_string_literal: true

class OrganizationResource < ActiveDataSource::Resource
  model Organization

  searchable  :name, :code
  sortable    :name, :code, :plan, :created_at
  filterable  :plan
  filterable  :name, operators: %i[eq contains starts_with]

  serializer OrganizationSerializer

  field :id
  field :name do
    type     :string
    required true
  end
  field :code do
    type     :string
    required true
  end
  field :plan do
    type    :select
    options %w[free pro enterprise]
    default "free"
  end
  field :created_at, read_only: true

  has_many :users, resource: UserResource

  allowed_filters :plan, :name, :code
  allowed_sorts   :name, :code, :plan, :created_at
  allowed_fields  :id, :name, :code, :plan, :created_at

  default_page_size 25
  allowed_aggregates :count
end
