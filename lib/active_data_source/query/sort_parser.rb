# frozen_string_literal: true

module ActiveDataSource
  module Query
    # SortParser converts the `sort` parameter into an array of SortNode objects.
    #
    # Syntax:
    #   sort=name                → [SortNode(field: "name", direction: :asc)]
    #   sort=-created_at        → [SortNode(field: "created_at", direction: :desc)]
    #   sort=-created_at,name   → [SortNode(desc), SortNode(asc)]
    class SortParser
      # @param resource [Class] the Resource class for allowlist validation
      def initialize(resource)
        @resource = resource
      end

      # Parse the `sort` query string value.
      #
      # @param raw_sort [String, Array, nil]
      # @return [Array<SortNode>]
      def parse(raw_sort)
        return default_sort_nodes if raw_sort.blank?

        tokens = Array(raw_sort).flat_map { |s| s.to_s.split(",") }.map(&:strip).reject(&:empty?)
        nodes = tokens.map { |token| parse_token(token) }.compact

        nodes.empty? ? default_sort_nodes : nodes
      end

      private

      def parse_token(token)
        if token.start_with?("-")
          field = token[1..].to_sym
          direction = :desc
        else
          field = token.to_sym
          direction = :asc
        end

        validate_sort!(field)
        SortNode.new(field: field.to_s, direction: direction)
      end

      def validate_sort!(field)
        return if @resource._ads_allowed_sorts.empty?
        return if @resource.sort_allowed?(field)

        raise Errors::Base,
              "Sorting by '#{field}' is not allowed on #{@resource.name}. " \
              "Allowed: #{@resource._ads_allowed_sorts.join(', ')}"
      end

      def default_sort_nodes
        field = @resource._ads_default_sort_field
        return [] unless field

        [SortNode.new(field: field.to_s, direction: @resource._ads_default_sort_dir)]
      end
    end
  end
end
