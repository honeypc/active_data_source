# frozen_string_literal: true

class TaskResource < ActiveDataSource::Resource
  model Task

  searchable  :title
  sortable    :title, :status, :priority, :created_at
  filterable  :status, :priority, :project_id

  field :id
  field :title do
    type     :string
    required true
  end
  field :status do
    type    :select
    options Task.statuses.keys
    default "todo"
  end
  field :priority do
    type    :select
    options Task.priorities.keys
    default "medium"
  end
  field :project_id,  read_only: true
  field :assignee_id
  field :created_at,  read_only: true

  belongs_to :project

  allowed_filters :status, :priority, :project_id
  allowed_sorts   :title, :status, :priority, :created_at
  allowed_fields  :id, :title, :status, :priority, :project_id, :assignee_id, :created_at

  default_page_size 25
  allowed_aggregates :count
end
