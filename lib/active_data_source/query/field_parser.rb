# frozen_string_literal: true

module ActiveDataSource
  module Query
    # FieldParser converts the `fields` parameter into a FieldNode.
    #
    # @example
    #   fields=id,name,email  →  FieldNode.new(fields: ["id", "name", "email"])
    class FieldParser
      # @param resource [Class] Resource class
      def initialize(resource)
        @resource = resource
      end

      # Parse the `fields` query param value.
      #
      # @param raw_fields [String, nil]
      # @return [FieldNode, nil]
      def parse(raw_fields)
        return nil if raw_fields.blank?

        requested = raw_fields.to_s.split(",").map(&:strip).reject(&:empty?).map(&:to_sym)
        return nil if requested.empty?

        # Validate against allowed_fields allowlist
        if @resource._ads_allowed_fields.any?
          invalid = requested.reject { |f| @resource.field_allowed?(f) }
          if invalid.any?
            raise Errors::Base,
                  "Fields not allowed: #{invalid.join(', ')}. " \
                  "Allowed: #{@resource._ads_allowed_fields.join(', ')}"
          end
        end

        FieldNode.new(fields: requested.map(&:to_s))
      end
    end
  end
end
