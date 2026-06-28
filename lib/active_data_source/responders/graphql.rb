# frozen_string_literal: true

module ActiveDataSource
  module Responders
    # GraphQL Connection-style responder.
    # Produces a `{ data: { edges: [...], pageInfo: {...} }, meta: {...} }` envelope
    # compatible with Relay-style cursor pagination.
    module Graphql
      class << self
        # Render a paginated collection as a GraphQL Connection.
        #
        # @param controller [ActionController::Base]
        # @param result     [Query::Pipeline::Result]
        # @param resource   [Class]
        def render_collection(controller, result, resource)
          records = Array(result.records)
          edges   = records.map { |r| { node: r.as_json, cursor: encode_cursor(r.id) } }

          page_info = {
            hasNextPage:     result.meta[:next].present?,
            hasPreviousPage: result.meta[:prev].present?,
            startCursor:     edges.first&.dig(:cursor),
            endCursor:       edges.last&.dig(:cursor)
          }

          payload = {
            data: {
              edges:    edges,
              pageInfo: page_info
            },
            meta:   result.meta,
            errors: []
          }

          controller.render(json: payload, status: :ok)
        end

        # Render a single record.
        def render_record(controller, record, _resource, status: 200)
          controller.render(json: { data: { node: record.as_json }, errors: [] }, status: status)
        end

        # Render an error.
        def render_error(controller, error, _resource, status: 422)
          errors = error.respond_to?(:to_h) ? [error.to_h] : [{ message: error.message }]
          controller.render(json: { data: nil, errors: errors }, status: status)
        end

        private

        def encode_cursor(id)
          Base64.strict_encode64(id.to_s)
        end
      end
    end
  end
end
