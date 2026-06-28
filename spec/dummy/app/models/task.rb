# frozen_string_literal: true

class Task < ApplicationRecord
  acts_as_tenant :organization

  belongs_to :project
  belongs_to :assignee, class_name: "User", optional: true

  enum :status,   { todo: "todo", in_progress: "in_progress", done: "done" }
  enum :priority, { low: "low", medium: "medium", high: "high", critical: "critical" }

  validates :title, presence: true
end
