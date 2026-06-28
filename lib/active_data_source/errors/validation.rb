# frozen_string_literal: true

module ActiveDataSource
  module Errors
    # Raised when a record fails model validations.
    # Wraps ActiveRecord::Base#errors into the standard error envelope.
    class Validation < Base
      attr_reader :model_errors

      # @param record [ActiveRecord::Base] the invalid record
      # @param resource [Class, nil]
      # @param action   [Symbol, nil]
      def initialize(record, resource: nil, action: nil)
        @model_errors = record.errors
        super(
          "Validation failed: #{record.errors.full_messages.join(', ')}",
          resource: resource,
          action:   action,
          code:     "validation_error"
        )
      end

      # Returns structured validation errors per field.
      # @return [Array<Hash>]
      def error_details
        model_errors.messages.flat_map do |field, messages|
          messages.map do |msg|
            { field: field, message: "#{field.to_s.humanize} #{msg}" }
          end
        end
      end

      # Serialize with per-field detail.
      # @return [Hash]
      def to_h
        super.merge(details: error_details)
      end
    end
  end
end
