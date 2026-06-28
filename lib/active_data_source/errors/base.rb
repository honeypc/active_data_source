# frozen_string_literal: true

module ActiveDataSource
  module Errors
    # Base error class for all ActiveDataSource errors.
    # Carries context about the resource and action that raised the error.
    class Base < StandardError
      attr_reader :resource, :action, :field, :code

      # @param message  [String]
      # @param resource [Class, nil]   the Resource class
      # @param action   [Symbol, nil]  the controller action
      # @param field    [Symbol, nil]  the field involved
      # @param code     [String, nil]  a machine-readable error code
      def initialize(message = nil, resource: nil, action: nil, field: nil, code: nil)
        super(message)
        @resource = resource
        @action   = action
        @field    = field
        @code     = code || self.class.name.demodulize.underscore
      end

      # Serialize to a hash suitable for JSON error responses.
      # @return [Hash]
      def to_h
        {
          code:     code,
          message:  message,
          resource: resource&.name,
          action:   action,
          field:    field
        }.compact
      end
    end
  end
end
