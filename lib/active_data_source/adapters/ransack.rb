# frozen_string_literal: true

module ActiveDataSource
  module Adapters
    # Ransack adapter — translates ADS FilterNode operators to Ransack predicates
    # and applies search via ransack's `q` API.
    #
    # Operator mapping:
    #   eq          → _eq
    #   neq         → _not_eq
    #   contains    → _cont
    #   starts_with → _start
    #   ends_with   → _end
    #   matches     → _matches
    #   gt          → _gt
    #   gte         → _gteq
    #   lt          → _lt
    #   lte         → _lteq
    #   in          → _in
    #   not_in      → _not_in
    #   null        → _null
    #   not_null    → _not_null
    #   blank       → _blank
    #   present     → _present
    #   true        → _true
    #   false       → _false
    module Ransack
      OPERATOR_MAP = {
        eq:          "_eq",
        neq:         "_not_eq",
        gt:          "_gt",
        gte:         "_gteq",
        lt:          "_lt",
        lte:         "_lteq",
        contains:    "_cont",
        starts_with: "_start",
        ends_with:   "_end",
        matches:     "_matches",
        in:          "_in",
        not_in:      "_not_in",
        null:        "_null",
        not_null:    "_not_null",
        blank:       "_blank",
        present:     "_present",
        true:        "_true",
        false:       "_false"
      }.freeze

      class << self
        # Apply filters to the scope using Ransack.
        #
        # @param scope   [ActiveRecord::Relation]
        # @param filters [Array<FilterNode>]
        # @param resource [Class]
        # @return [ActiveRecord::Relation]
        def apply_filters(scope, filters, resource)
          return scope if filters.empty?

          ransack_params = build_ransack_params(filters, resource)
          scope.ransack(ransack_params).result(distinct: true)
        end

        # Apply a full-text search across searchable fields using Ransack.
        #
        # @param scope    [ActiveRecord::Relation]
        # @param search   [SearchNode]
        # @param resource [Class]
        # @return [ActiveRecord::Relation]
        def apply_search(scope, search, resource)
          return scope if search.nil? || search.term.blank?

          # Build OR combination: name_or_email_cont
          fields = search.fields.map { |f| "#{f}_cont" }.join("_or_")
          scope.ransack({ fields => search.term }).result(distinct: true)
        end

        # Register a custom operator mapping.
        # Useful when the Ransack version provides custom predicates.
        #
        # @param ads_operator  [Symbol] ADS canonical operator
        # @param ransack_pred  [String] Ransack predicate suffix
        def register_operator(ads_operator, ransack_pred)
          OPERATOR_MAP[ads_operator.to_sym] = ransack_pred
        end

        private

        def build_ransack_params(filters, _resource)
          params = {}
          filters.each do |node|
            ransack_key = ransack_key_for(node)
            next unless ransack_key

            params[ransack_key] = ransack_value_for(node)
          end
          params
        end

        # Convert a FilterNode to a Ransack param key.
        # Nested: organization.name → organization_name_cont
        def ransack_key_for(node)
          # Handle relative date operators as custom scopes
          if Query::Operators.relative_date?(node.operator)
            return ransack_date_key(node)
          end

          predicate = OPERATOR_MAP[node.operator]
          return nil unless predicate

          field_path = node.path.empty? ? node.field : "#{node.path.join('_')}_#{node.field}"
          "#{field_path}#{predicate}"
        end

        def ransack_value_for(node)
          if Query::Operators.relative_date?(node.operator)
            range = Query::Operators.date_range_for(node.operator)
            return range ? [range.first, range.last] : nil
          end

          node.value
        end

        def ransack_date_key(node)
          field_path = node.path.empty? ? node.field : "#{node.path.join('_')}_#{node.field}"
          "#{field_path}_between"
        end
      end
    end
  end
end
