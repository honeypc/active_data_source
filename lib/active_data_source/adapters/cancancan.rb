# frozen_string_literal: true

module ActiveDataSource
  module Adapters
    # CanCanCan authorization adapter.
    # Uses ability.accessible_by for scope filtering.
    module Cancancan
      class << self
        # Apply CanCanCan accessible_by scope.
        #
        # @param scope    [ActiveRecord::Relation]
        # @param user     [Object] current_user
        # @param resource [Class] Resource class
        # @return [ActiveRecord::Relation]
        def apply_scope(scope, user, resource)
          require "cancancan"

          ability = resolve_ability(user)
          model   = resource._ads_model || scope.model

          scope.accessible_by(ability, :read).merge(scope)
        rescue ::CanCan::Error => e
          raise Errors::Authorization, e.message
        end

        # Authorize a record + action via CanCanCan.
        #
        # @param user   [Object]
        # @param record [ActiveRecord::Base]
        # @param action [Symbol]
        # @param resource [Class]
        # @raise [ActiveDataSource::Errors::Authorization]
        def authorize!(user, record, action, _resource)
          require "cancancan"

          ability = resolve_ability(user)

          unless ability.can?(action, record)
            raise Errors::Authorization,
                  "Not authorized to #{action} this #{record.class.name}"
          end
        end

        private

        def resolve_ability(user)
          "Ability".constantize.new(user)
        rescue NameError
          raise Errors::Authorization, "CanCanCan Ability class not found. Define an Ability class."
        end
      end
    end
  end
end
