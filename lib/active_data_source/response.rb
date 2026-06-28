# frozen_string_literal: true

module ActiveDataSource
  # Response builds the standard JSON envelope from a Pipeline::Result.
  #
  # Standard envelope:
  # {
  #   "data":       [...],
  #   "meta":       { page, per_page, total, pages },
  #   "links":      { self, next, prev, first, last },
  #   "included":   [],
  #   "aggregates": {},
  #   "errors":     []
  # }
  class Response
    attr_reader :result, :resource, :serialized_data, :request_url, :errors

    # @param result       [Query::Pipeline::Result, nil]
    # @param resource     [Class]
    # @param request_url  [String, nil]  full request URL for link generation
    # @param errors       [Array<Hash>]  pre-built error hashes
    def initialize(result: nil, resource:, request_url: nil, errors: [])
      @result       = result
      @resource     = resource
      @request_url  = request_url
      @errors       = errors
    end

    # Build and return the complete response envelope.
    #
    # @return [Hash]
    def to_h
      if @errors.any?
        error_envelope
      else
        success_envelope
      end
    end

    # Returns the HTTP status code.
    # @return [Integer]
    def http_status
      @errors.any? ? error_status : 200
    end

    private

    def success_envelope
      {
        data:       serialize_records,
        meta:       build_meta,
        links:      build_links,
        included:   [],
        aggregates: result&.aggregates || {},
        errors:     []
      }
    end

    def error_envelope
      {
        data:   nil,
        meta:   {},
        errors: @errors
      }
    end

    def serialize_records
      return [] if result.nil? || result.records.nil?

      serializer_adapter = resolve_serializer_adapter
      return serializer_adapter.serialize(result.records, resource, result.context) if serializer_adapter

      # Fallback: as_json
      records = result.records
      records.respond_to?(:map) ? records.map(&:as_json) : records.as_json
    end

    def build_meta
      return {} unless result

      meta = result.meta.dup
      meta[:resource] = resource.resource_name
      meta
    end

    def build_links
      return {} unless request_url && result

      meta = result.meta
      uri  = URI.parse(request_url)

      links = { self: request_url }

      if meta[:next]
        links[:next] = build_page_url(uri, meta[:next], meta[:per_page])
      end

      if meta[:prev]
        links[:prev] = build_page_url(uri, meta[:prev], meta[:per_page])
      end

      links[:first] = build_page_url(uri, 1, meta[:per_page]) if meta[:pages] && meta[:pages] > 1
      links[:last]  = build_page_url(uri, meta[:pages], meta[:per_page]) if meta[:pages]

      links
    rescue URI::InvalidURIError
      {}
    end

    def build_page_url(uri, page, per_page)
      query = URI.decode_www_form(uri.query || "").to_h
      query["page"]     = page
      query["per_page"] = per_page
      uri.query = URI.encode_www_form(query)
      uri.to_s
    end

    def resolve_serializer_adapter
      return nil if resource._ads_serializer.nil?

      config = ActiveDataSource.configuration
      return nil if config.serializer == :none

      ActiveDataSource.load_adapter(:serializer, config.serializer)
    rescue LoadError
      nil
    end

    def error_status
      auth_error = @errors.find { |e| e[:code] == "forbidden" }
      auth_error ? 403 : 422
    end
  end
end
