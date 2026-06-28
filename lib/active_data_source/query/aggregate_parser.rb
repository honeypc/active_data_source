# frozen_string_literal: true

module ActiveDataSource
  module Query
    # AggregateParser converts the `aggregate` parameter into an array of AggregateNode objects.
    #
    # Syntax:
    #   aggregate=count          →  [AggregateNode(function: :count, field: nil)]
    #   aggregate=sum:salary     →  [AggregateNode(function: :sum, field: "salary")]
    #   aggregate=count,avg:age  →  two nodes
    class AggregateParser
      VALID_FUNCTIONS = Query::AGGREGATE_FUNCTIONS

      # @param resource [Class] Resource class
      def initialize(resource)
        @resource = resource
      end

      # Parse the `aggregate` query param.
      #
      # @param raw_aggregate [String, nil]
      # @return [Array<AggregateNode>]
      def parse(raw_aggregate)
        return [] if raw_aggregate.blank?

        tokens = raw_aggregate.to_s.split(",").map(&:strip).reject(&:empty?)
        tokens.map { |token| parse_token(token) }.compact
      end

      private

      def parse_token(token)
        if token.include?(":")
          function_str, field = token.split(":", 2)
        else
          function_str = token
          field        = nil
        end

        function = function_str.to_sym.downcase
        validate_aggregate!(function, field)

        AggregateNode.new(function: function, field: field&.strip)
      end

      def validate_aggregate!(function, field)
        unless VALID_FUNCTIONS.include?(function)
          raise Errors::Base,
                "Unknown aggregate function '#{function}'. " \
                "Allowed: #{VALID_FUNCTIONS.join(', ')}"
        end

        return unless @resource._ads_allowed_aggregates.any?

        token = field ? "#{function}:#{field}" : function.to_s
        return if @resource._ads_allowed_aggregates.include?(token)
        return if @resource._ads_allowed_aggregates.include?(function.to_s)

        raise Errors::Base,
              "Aggregate '#{token}' is not allowed on #{@resource.name}. " \
              "Allowed: #{@resource._ads_allowed_aggregates.join(', ')}"
      end
    end
  end
end
