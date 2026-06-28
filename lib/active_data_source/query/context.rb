# frozen_string_literal: true

module ActiveDataSource
  module Query
    # Context is a value object that holds all parsed query AST nodes.
    # It is built by Query::Builder and consumed by Query::Pipeline.
    #
    # @attr filters      [Array<FilterNode>]
    # @attr sorts        [Array<SortNode>]
    # @attr search       [SearchNode, nil]
    # @attr includes     [IncludeNode, nil]
    # @attr fields       [FieldNode, nil]
    # @attr groups       [GroupNode, nil]
    # @attr aggregates   [Array<AggregateNode>]
    # @attr pagination   [PaginationNode]
    # @attr user         [Object, nil] current_user for authorization
    # @attr tenant       [Object, nil] current_tenant for multi-tenancy
    # @attr resource     [Class] the Resource class
    # @attr raw_params   [Hash] original params for debugging
    Context = Data.define(
      :filters,
      :sorts,
      :search,
      :includes,
      :fields,
      :groups,
      :aggregates,
      :pagination,
      :user,
      :tenant,
      :resource,
      :raw_params
    ) do
      # Returns true if any filters are present.
      def filtered?
        filters.any?
      end

      # Returns true if a search term is present.
      def searching?
        !search.nil?
      end

      # Returns true if explicit sort directives exist.
      def sorted?
        sorts.any?
      end

      # Returns true if includes are requested.
      def including?
        !includes.nil? && includes.associations.any?
      end

      # Returns true if sparse fieldsets are requested.
      def fields_selected?
        !fields.nil? && fields.fields.any?
      end

      # Returns true if grouping is requested.
      def grouped?
        !groups.nil? && groups.fields.any?
      end

      # Returns true if aggregates are requested.
      def aggregating?
        aggregates.any?
      end
    end
  end
end
