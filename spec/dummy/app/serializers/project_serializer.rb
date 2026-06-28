# frozen_string_literal: true

class ProjectSerializer < Blueprinter::Base
  identifier :id
  fields :name, :status, :organization_id, :created_at
end
