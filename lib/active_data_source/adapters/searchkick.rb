# frozen_string_literal: true

module ActiveDataSource
  module Adapters
    # Searchkick search adapter.
    # Uses Searchkick's search API and merges resulting IDs back into the AR scope.
    module Searchkick
      class << self
        # Apply Searchkick search to the scope.
        #
        # @param scope    [ActiveRecord::Relation]
        # @param search   [SearchNode]
        # @param resource [Class]
        # @return [ActiveRecord::Relation]
        def apply_search(scope, search, resource)
          require "searchkick"

          model = resource._ads_model

          results = model.search(
            search.term,
            fields: search.fields,
            where:  existing_where_conditions(scope),
            execute: false
          )

          ids = results.map(&:id)
          scope.where(id: ids)
        end

        # Filters are still applied via ActiveRecord (Searchkick handles search only).
        # @param scope    [ActiveRecord::Relation]
        # @param filters  [Array<FilterNode>]
        # @param resource [Class]
        # @return [ActiveRecord::Relation]
        def apply_filters(scope, filters, resource)
          # Delegate to Ransack for filter application
          require_relative "ransack"
          Ransack.apply_filters(scope, filters, resource)
        end

        private

        def existing_where_conditions(scope)
          # Extract any existing where conditions to pass to Searchkick
          scope.where_values_hash
        rescue StandardError
          {}
        end
      end
    end
  end
end
