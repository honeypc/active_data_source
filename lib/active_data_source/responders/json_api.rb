# frozen_string_literal: true

module ActiveDataSource
  module Responders
    # JSON:API 1.1 compliant responder.
    # Produces the standard JSON:API envelope with `data`, `meta`, `links`, `included`, `errors`.
    module JsonApi
      CONTENT_TYPE = "application/vnd.api+json"

      class << self
        # Render a paginated collection in JSON:API format.
        #
        # @param controller [ActionController::Base]
        # @param result     [Query::Pipeline::Result]
        # @param resource   [Class]
        def render_collection(controller, result, resource)
          records   = result.records
          meta      = result.meta
          type_name = resource.resource_name

          data = Array(records).map { |r| serialize_as_resource(r, type_name, resource) }

          payload = {
            data:  data,
            meta:  meta.merge(resource: type_name),
            links: build_links(controller.request.url, meta),
            included: [],
            errors: []
          }

          controller.render(json: payload, status: :ok, content_type: CONTENT_TYPE)
        end

        # Render a single record.
        def render_record(controller, record, resource, status: 200)
          type_name = resource.resource_name
          payload   = {
            data:   serialize_as_resource(record, type_name, resource),
            errors: []
          }
          controller.render(json: payload, status: status, content_type: CONTENT_TYPE)
        end

        # Render an error.
        def render_error(controller, error, _resource, status: 422)
          errors = if error.respond_to?(:to_h)
                     [jsonapi_error(error)]
                   else
                     [{ title: "Error", detail: error.message }]
                   end

          controller.render(json: { errors: errors }, status: status, content_type: CONTENT_TYPE)
        end

        private

        def serialize_as_resource(record, type_name, resource)
          attrs = if resource._ads_serializer && ActiveDataSource.configuration.serializer != :none
                    adapter = ActiveDataSource.load_adapter(:serializer, ActiveDataSource.configuration.serializer)
                    context = OpenStruct.new(fields_selected?: false, including?: false)
                    adapter.serialize(record, resource, context)
                  else
                    record.as_json
                  end

          {
            id:         record.id.to_s,
            type:       type_name,
            attributes: attrs.except("id")
          }
        rescue LoadError
          { id: record.id.to_s, type: type_name, attributes: record.as_json.except("id") }
        end

        def build_links(url, meta)
          links = { self: url }
          uri   = URI.parse(url)
          links[:next]  = page_url(uri, meta[:next], meta[:per_page])  if meta[:next]
          links[:prev]  = page_url(uri, meta[:prev], meta[:per_page])  if meta[:prev]
          links[:first] = page_url(uri, 1, meta[:per_page])            if meta[:pages]&.> 1
          links[:last]  = page_url(uri, meta[:pages], meta[:per_page]) if meta[:pages]
          links
        rescue URI::InvalidURIError
          {}
        end

        def page_url(uri, page, per_page)
          q = URI.decode_www_form(uri.query || "").to_h
          q["page"] = page; q["per_page"] = per_page
          uri.query = URI.encode_www_form(q)
          uri.to_s
        end

        def jsonapi_error(error)
          { code: error.code, title: error.class.name.demodulize, detail: error.message }
        end
      end
    end
  end
end
