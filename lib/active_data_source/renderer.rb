# frozen_string_literal: true

module ActiveDataSource
  # Renderer selects the correct responder and delegates rendering.
  # Called from the Controller concern.
  class Renderer
    # @param controller [ActionController::Base]
    # @param resource   [Class]
    def initialize(controller, resource)
      @controller = controller
      @resource   = resource
    end

    # Render a Pipeline::Result as the configured response format.
    #
    # @param result [Query::Pipeline::Result]
    def render_collection(result)
      responder_class.render_collection(@controller, result, @resource)
    end

    # Render a single record.
    #
    # @param record  [ActiveRecord::Base]
    # @param status  [Integer]
    def render_record(record, status: 200)
      responder_class.render_record(@controller, record, @resource, status: status)
    end

    # Render an error response.
    #
    # @param error  [Errors::Base, StandardError]
    # @param status [Integer]
    def render_error(error, status: 422)
      responder_class.render_error(@controller, error, @resource, status: status)
    end

    # Render the resource schema.
    #
    # @param schema [Hash]
    def render_schema(schema)
      @controller.render(json: schema, status: :ok)
    end

    private

    def responder_class
      format = ActiveDataSource.configuration.response_format

      case format
      when :json_api then Responders::JsonApi
      when :graphql  then Responders::Graphql
      else                Responders::Json
      end
    end
  end
end
