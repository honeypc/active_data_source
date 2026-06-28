# frozen_string_literal: true

class ProjectResource < ActiveDataSource::Resource
  model Project

  searchable  :name
  sortable    :name, :status, :created_at
  filterable  :status, :organization_id
  filterable  :name, operators: %i[eq contains starts_with]

  serializer ProjectSerializer

  field :id
  field :name do
    type     :string
    required true
  end
  field :status do
    type    :select
    options Project.statuses.keys
    default "active"
  end
  field :organization_id, read_only: true
  field :created_at,      read_only: true

  belongs_to :organization, resource: OrganizationResource
  has_many   :tasks,        resource: TaskResource

  allowed_filters :status, :name, :organization_id
  allowed_sorts   :name, :status, :created_at
  allowed_fields  :id, :name, :status, :organization_id, :created_at

  default_page_size 25
  allowed_aggregates :count

  exportable
end
