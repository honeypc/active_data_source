# frozen_string_literal: true

class UserSerializer < Blueprinter::Base
  identifier :id

  fields :name, :email, :status, :role, :age, :created_at, :updated_at

  field :display_name do |user|
    user.display_name
  end

  association :organization, blueprint: OrganizationSerializer, if: ->(_fn, _obj, opts) { opts[:include_org] }
end
