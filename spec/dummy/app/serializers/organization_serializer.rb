# frozen_string_literal: true

class OrganizationSerializer < Blueprinter::Base
  identifier :id
  fields :name, :code, :plan, :created_at
end
