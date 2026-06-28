# frozen_string_literal: true

module ActiveDataSource
  module Adapters
    # acts_as_tenant multi-tenancy adapter.
    # Relies on ActsAsTenant.current_tenant being set upstream (e.g. in a controller concern),
    # or applies the tenant explicitly if provided in the query context.
    module ActsAsTenant
      class << self
        # Apply tenant scoping to the scope.
        # If ActsAsTenant.current_tenant is already set, this is a no-op.
        # Otherwise applies the provided tenant.
        #
        # @param scope  [ActiveRecord::Relation]
        # @param tenant [Object]
        # @return [ActiveRecord::Relation]
        def apply_scope(scope, tenant)
          require "acts_as_tenant"

          # Already scoped by middleware/controller concern
          return scope if ::ActsAsTenant.current_tenant.present?

          # Apply tenant context explicitly
          ::ActsAsTenant.with_tenant(tenant) { scope.all }
        rescue NameError
          scope
        end
      end
    end
  end
end
