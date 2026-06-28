# frozen_string_literal: true

module ActiveDataSource
  # Request wraps ActionDispatch::Request and provides helpers for
  # extracting query parameters relevant to ActiveDataSource.
  class Request
    attr_reader :raw_request, :params

    # @param request [ActionDispatch::Request]
    def initialize(request)
      @raw_request = request
      @params      = extract_params(request)
    end

    # Build a Query::Context from this request for a given resource.
    #
    # @param resource [Class]
    # @param user     [Object, nil]
    # @param tenant   [Object, nil]
    # @return [Query::Context]
    def build_context(resource, user: nil, tenant: nil)
      Query::Builder.new(resource).build(@params, user: user, tenant: tenant)
    end

    # Returns the filter params hash (raw).
    def filter_params
      @params[:filter]
    end

    # Returns the sort string.
    def sort_param
      @params[:sort]
    end

    # Returns the search term.
    def search_param
      @params[:search]
    end

    # Returns the include string.
    def include_param
      @params[:include]
    end

    # Returns requested fields string.
    def fields_param
      @params[:fields]
    end

    # Returns the page number.
    def page_param
      @params[:page]&.to_i || 1
    end

    # Returns per_page.
    def per_page_param
      @params[:per_page]&.to_i
    end

    private

    def extract_params(request)
      if request.respond_to?(:parameters)
        request.parameters.with_indifferent_access
      elsif request.respond_to?(:params)
        request.params.respond_to?(:to_unsafe_h) ? request.params.to_unsafe_h.with_indifferent_access : request.params
      else
        {}.with_indifferent_access
      end
    end
  end
end
