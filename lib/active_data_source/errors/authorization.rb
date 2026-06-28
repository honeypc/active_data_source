# frozen_string_literal: true

module ActiveDataSource
  module Errors
    # Raised when an authorization check fails.
    # Maps to HTTP 403 Forbidden in the controller.
    class Authorization < Base
      # @param message  [String]
      # @param resource [Class, nil]
      # @param action   [Symbol, nil]
      def initialize(message = "Not authorized", resource: nil, action: nil)
        super(message, resource: resource, action: action, code: "forbidden")
      end

      # HTTP status to use in responses.
      # @return [Integer]
      def http_status
        403
      end
    end
  end
end
