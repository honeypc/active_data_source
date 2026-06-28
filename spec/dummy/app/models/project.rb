# frozen_string_literal: true

# == Schema Information
# Table name: projects
#   id              :integer  not null, primary key
#   name            :string   not null
#   status          :string   default("active")
#   organization_id :integer
#   created_at      :datetime not null
#   updated_at      :datetime not null

class Project < ApplicationRecord
  acts_as_tenant :organization

  belongs_to :organization
  has_many   :tasks,               dependent: :destroy
  has_many   :project_assignments, dependent: :destroy
  has_many   :members, through: :project_assignments, source: :assignee

  enum :status, { active: "active", archived: "archived", completed: "completed" }

  validates :name, presence: true
end
