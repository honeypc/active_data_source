# frozen_string_literal: true

module ActiveDataSource
  module Query
    # All AST node classes live here. Nodes are value objects (immutable after creation).
    # Adapters consume these nodes to produce ActiveRecord scopes or adapter-specific queries.

    # Base class for all query AST nodes.
    Node = Data.define do
      def inspect
        "#<#{self.class.name} #{to_h.inspect}>"
      end
    end

    # ---------------------------------------------------------------------------
    # FilterNode — represents a single filter condition.
    #
    # @example filter[status][eq]=active
    #   FilterNode.new(field: "status", operator: :eq, value: "active", path: [])
    #
    # @example filter[organization.name][contains]=OpenAI
    #   FilterNode.new(field: "name", operator: :contains, value: "OpenAI",
    #                  path: ["organization"])
    # ---------------------------------------------------------------------------
    FilterNode = Data.define(:field, :operator, :value, :path) do
      # @return [String] dot-separated path + field, e.g. "organization.name"
      def full_field
        (path + [field]).join(".")
      end

      # Returns true if this filter traverses an association.
      def nested?
        path.any?
      end
    end

    # ---------------------------------------------------------------------------
    # SortNode — represents a single sort directive.
    #
    # @example sort=-created_at
    #   SortNode.new(field: "created_at", direction: :desc)
    # ---------------------------------------------------------------------------
    SortNode = Data.define(:field, :direction) do
      def ascending?
        direction == :asc
      end

      def descending?
        direction == :desc
      end
    end

    # ---------------------------------------------------------------------------
    # SearchNode — represents a full-text search.
    #
    # @example search=john
    #   SearchNode.new(term: "john", fields: ["name", "email"])
    # ---------------------------------------------------------------------------
    SearchNode = Data.define(:term, :fields)

    # ---------------------------------------------------------------------------
    # IncludeNode — represents a set of associations to eager-load.
    #
    # @example include=organization,roles
    #   IncludeNode.new(associations: ["organization", "roles"])
    # ---------------------------------------------------------------------------
    IncludeNode = Data.define(:associations)

    # ---------------------------------------------------------------------------
    # FieldNode — represents a sparse fieldset selection.
    #
    # @example fields=id,name,email
    #   FieldNode.new(fields: ["id", "name", "email"])
    # ---------------------------------------------------------------------------
    FieldNode = Data.define(:fields)

    # ---------------------------------------------------------------------------
    # GroupNode — represents GROUP BY fields.
    #
    # @example group=organization
    #   GroupNode.new(fields: ["organization"])
    # ---------------------------------------------------------------------------
    GroupNode = Data.define(:fields)

    # ---------------------------------------------------------------------------
    # AggregateNode — represents a single aggregate function.
    #
    # @example aggregate=count,sum:salary
    #   [AggregateNode.new(function: :count, field: nil),
    #    AggregateNode.new(function: :sum, field: "salary")]
    # ---------------------------------------------------------------------------
    AggregateNode = Data.define(:function, :field) do
      def with_field?
        !field.nil?
      end

      def to_sql_fragment(table_name = nil)
        col = field ? "#{table_name ? "#{table_name}." : ""}#{field}" : "*"
        "#{function.upcase}(#{col})"
      end
    end

    # Valid aggregate function names (defined after AggregateNode to avoid Data.define constant issues)
    AGGREGATE_FUNCTIONS = %i[count sum avg min max].freeze

    # ---------------------------------------------------------------------------
    # PaginationNode — represents pagination parameters.
    #
    # @example page=2&per_page=25
    #   PaginationNode.new(page: 2, per_page: 25, cursor: nil, strategy: :offset)
    # ---------------------------------------------------------------------------
    PaginationNode = Data.define(:page, :per_page, :cursor, :strategy) do
      def offset_strategy?
        strategy == :offset
      end

      def cursor_strategy?
        strategy == :cursor
      end

      def offset
        return 0 if page <= 1

        (page - 1) * per_page
      end
    end
  end
end
