# frozen_string_literal: true

module ActiveDataSource
  module Adapters
    # Pundit authorization adapter.
    # Wraps policy_scope and authorize for use outside of controller context.
    module Pundit
      class << self
        # Apply Pundit policy_scope to the given scope.
        #
        # @param scope    [ActiveRecord::Relation]
        # @param user     [Object] current_user
        # @param resource [Class] Resource class
        # @return [ActiveRecord::Relation]
        def apply_scope(scope, user, resource)
          require "pundit"

          policy_class = resource.policy(nil)

          if policy_class.nil?
            # Fall back to Pundit auto-detection
            ::Pundit.policy_scope!(user, scope.model || scope)
          else
            scope_class = "#{policy_class.name}::Scope".safe_constantize
            if scope_class
              scope_class.new(user, scope).resolve
            else
              ::Pundit.policy_scope!(user, scope.model || scope)
            end
          end
        rescue ::Pundit::NotDefinedError
          # No policy scope defined — return unscoped
          scope
        end

        # Authorize a single record action.
        #
        # @param user     [Object]
        # @param record   [ActiveRecord::Base]
        # @param action   [Symbol] e.g. :show?, :update?
        # @param resource [Class]
        # @raise [ActiveDataSource::Errors::Authorization]
        def authorize!(user, record, action, resource)
          require "pundit"

          policy_class = resource.policy(nil)
          policy = if policy_class
                     policy_class.new(user, record)
                   else
                     ::Pundit.policy!(user, record)
                   end

          unless policy.public_send(action)
            raise Errors::Authorization,
                  "Not authorized to #{action.to_s.delete('?')} this #{record.class.name}"
          end
        rescue ::Pundit::NotAuthorizedError => e
          raise Errors::Authorization, e.message
        end
      end
    end
  end
end
