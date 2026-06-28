# frozen_string_literal: true

module ActiveDataSource
  module Query
    # FilterParser converts raw `filter[field][op]=value` parameters into
    # an array of FilterNode objects.
    #
    # Supports:
    #   filter[status][eq]=active
    #   filter[age][gte]=18
    #   filter[organization.name][contains]=OpenAI   (nested association)
    #   filter[created_at][between]=2024-01-01,2024-12-31
    #   filter[status][in]=active,inactive
    #   filter[archived][null]=1                      (valueless operator)
    class FilterParser
      # @param resource [Class] the Resource class for allowlist validation
      def initialize(resource)
        @resource = resource
      end

      # Parse the `filter` key from request params.
      #
      # @param raw_filters [Hash, ActionController::Parameters] e.g. { "status" => { "eq" => "active" } }
      # @return [Array<FilterNode>]
      def parse(raw_filters)
        return [] if raw_filters.blank?

        nodes = []
        raw_filters.each do |field_path, conditions|
          field_sym, path = parse_field_path(field_path.to_s)

          conditions = { "eq" => conditions } unless conditions.is_a?(Hash)

          conditions.each do |op_raw, value|
            operator = Operators.resolve(op_raw)
            validate_filter!(field_sym, operator)
            value    = coerce_value(operator, value)
            nodes << FilterNode.new(field: field_sym.to_s, operator: operator, value: value, path: path)
          end
        end
        nodes
      end

      private

      # Split "organization.name" → [:name, ["organization"]]
      def parse_field_path(raw)
        parts = raw.split(".")
        field = parts.pop.to_sym
        path  = parts
        [field, path]
      end

      def validate_filter!(field, _operator)
        # If allowlist is empty we allow all (dev convenience); otherwise enforce.
        return if @resource._ads_allowed_filters.empty?
        return if @resource.filter_allowed?(field)

        raise Errors::Base,
              "Filtering by '#{field}' is not allowed on #{@resource.name}. " \
              "Allowed: #{@resource._ads_allowed_filters.join(', ')}"
      end

      def coerce_value(operator, raw_value)
        return nil if Operators.valueless?(operator)

        case operator
        when :in, :not_in
          # "active,inactive" → ["active", "inactive"]
          Array(raw_value).flat_map { |v| v.to_s.split(",") }.map(&:strip)
        when :between
          parts = raw_value.to_s.split(",").map(&:strip)
          raise Errors::Base, "between operator requires exactly two values" unless parts.size == 2

          parts
        else
          raw_value
        end
      end
    end
  end
end
