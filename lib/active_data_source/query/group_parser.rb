# frozen_string_literal: true

module ActiveDataSource
  module Query
    # GroupParser converts the `group` parameter into a GroupNode.
    #
    # @example
    #   group=organization  →  GroupNode.new(fields: ["organization"])
    class GroupParser
      # @param resource [Class] Resource class
      def initialize(resource)
        @resource = resource
      end

      # Parse the `group` query param.
      #
      # @param raw_group [String, nil]
      # @return [GroupNode, nil]
      def parse(raw_group)
        return nil if raw_group.blank?

        fields = raw_group.to_s.split(",").map(&:strip).reject(&:empty?).map(&:to_sym)
        return nil if fields.empty?

        if @resource._ads_allowed_groups.any?
          invalid = fields.reject { |f| @resource._ads_allowed_groups.include?(f) }
          if invalid.any?
            raise Errors::Base,
                  "Grouping by #{invalid.join(', ')} is not allowed on #{@resource.name}. " \
                  "Allowed: #{@resource._ads_allowed_groups.join(', ')}"
          end
        end

        GroupNode.new(fields: fields.map(&:to_s))
      end
    end
  end
end
