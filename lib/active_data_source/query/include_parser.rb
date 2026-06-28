# frozen_string_literal: true

module ActiveDataSource
  module Query
    # IncludeParser converts the `include` parameter into an IncludeNode.
    #
    # @example
    #   include=organization,roles  →  IncludeNode.new(associations: ["organization", "roles"])
    class IncludeParser
      # @param resource [Class] Resource class
      def initialize(resource)
        @resource = resource
      end

      # Parse the `include` query param value.
      #
      # @param raw_include [String, nil]
      # @return [IncludeNode, nil]
      def parse(raw_include)
        return nil if raw_include.blank?

        requested = raw_include.to_s.split(",").map(&:strip).map(&:to_sym).reject(&:empty?)
        return nil if requested.empty?

        # Enforce maximum
        max = @resource._ads_maximum_includes
        if requested.size > max
          raise Errors::Base,
                "Too many includes requested. Maximum allowed is #{max}, got #{requested.size}."
        end

        # Validate each requested association
        if @resource._ads_allowed_includes.any?
          requested.each do |assoc|
            next if @resource.include_allowed?(assoc)

            raise Errors::Base,
                  "Including '#{assoc}' is not allowed on #{@resource.name}. " \
                  "Allowed: #{@resource._ads_allowed_includes.join(', ')}"
          end
        end

        IncludeNode.new(associations: requested.map(&:to_s))
      end
    end
  end
end
