# frozen_string_literal: true

module ActiveDataSource
  module Responders
    # Standard JSON responder — produces the ADS envelope format.
    module Json
      class << self
        # Render a paginated collection.
        #
        # @param controller [ActionController::Base]
        # @param result     [Query::Pipeline::Result]
        # @param resource   [Class]
        def render_collection(controller, result, resource)
          response = Response.new(
            result:      result,
            resource:    resource,
            request_url: controller.request.url
          )
          controller.render(json: response.to_h, status: :ok)
        end

        # Render a single record.
        #
        # @param controller [ActionController::Base]
        # @param record     [ActiveRecord::Base]
        # @param resource   [Class]
        # @param status     [Integer]
        def render_record(controller, record, resource, status: 200)
          serialized = serialize_record(record, resource, controller)
          controller.render(json: { data: serialized, errors: [] }, status: status)
        end

        # Render an error.
        #
        # @param controller [ActionController::Base]
        # @param error      [StandardError]
        # @param resource   [Class]
        # @param status     [Integer]
        def render_error(controller, error, _resource, status: 422)
          errors = if error.respond_to?(:to_h)
                     [error.to_h]
                   else
                     [{ code: "error", message: error.message }]
                   end

          controller.render(json: { data: nil, errors: errors }, status: status)
        end

        private

        def serialize_record(record, resource, controller)
          config = ActiveDataSource.configuration
          return record.as_json if config.serializer == :none || resource._ads_serializer.nil?

          adapter = ActiveDataSource.load_adapter(:serializer, config.serializer)
          # Build a minimal context for single-record serialization
          context = OpenStruct.new(fields_selected?: false, including?: false)
          adapter.serialize(record, resource, context)
        rescue LoadError
          record.as_json
        end
      end
    end
  end
end
