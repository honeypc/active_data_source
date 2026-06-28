# frozen_string_literal: true

module ActiveDataSource
  module Adapters
    # PgSearch adapter — uses pg_search for full-text search.
    module PgSearch
      class << self
        # Apply pg_search to the scope.
        # Expects the model to have pg_search_scope defined.
        #
        # @param scope    [ActiveRecord::Relation]
        # @param search   [SearchNode]
        # @param resource [Class]
        # @return [ActiveRecord::Relation]
        def apply_search(scope, search, resource)
          require "pg_search"

          model = resource._ads_model

          # Check if model has a default pg_search_scope
          if model.respond_to?(:search_by_term)
            model.search_by_term(search.term).merge(scope)
          elsif model.respond_to?(:pg_search)
            model.pg_search(search.term).merge(scope)
          else
            # Fallback: ILIKE across searchable fields
            conditions = search.fields.map { |f| "#{model.quoted_table_name}.#{f} ILIKE :term" }.join(" OR ")
            scope.where(conditions, term: "%#{search.term}%")
          end
        end

        # Filters are applied via ActiveRecord/Ransack.
        # @param scope    [ActiveRecord::Relation]
        # @param filters  [Array<FilterNode>]
        # @param resource [Class]
        # @return [ActiveRecord::Relation]
        def apply_filters(scope, filters, resource)
          require_relative "ransack"
          Ransack.apply_filters(scope, filters, resource)
        end
      end
    end
  end
end
