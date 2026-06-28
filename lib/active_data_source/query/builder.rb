# frozen_string_literal: true

module ActiveDataSource
  module Query
    # Builder orchestrates all parsers to produce a Query::Context from raw params.
    #
    # @example
    #   context = Query::Builder.new(UserResource).build(params, user: current_user)
    class Builder
      # @param resource [Class] the Resource class
      def initialize(resource)
        @resource = resource
      end

      # Build a Context from raw request params.
      #
      # @param params   [ActionController::Parameters, Hash]
      # @param user     [Object, nil]
      # @param tenant   [Object, nil]
      # @return [Query::Context]
      def build(params, user: nil, tenant: nil)
        p = params.respond_to?(:to_unsafe_h) ? params.to_unsafe_h.with_indifferent_access : params.with_indifferent_access

        Context.new(
          filters:    FilterParser.new(@resource).parse(p[:filter]),
          sorts:      SortParser.new(@resource).parse(p[:sort]),
          search:     SearchParser.new(@resource).parse(p[:search]),
          includes:   IncludeParser.new(@resource).parse(p[:include]),
          fields:     FieldParser.new(@resource).parse(p[:fields]),
          groups:     GroupParser.new(@resource).parse(p[:group]),
          aggregates: AggregateParser.new(@resource).parse(p[:aggregate]),
          pagination: build_pagination(p),
          user:       user,
          tenant:     tenant,
          resource:   @resource,
          raw_params: p.to_h
        )
      end

      private

      def build_pagination(p)
        page     = [p[:page].to_i, 1].max
        per_page = [
          [p[:per_page].to_i.nonzero? || @resource.effective_page_size,
           @resource.effective_maximum_page_size].min,
          1
        ].max

        PaginationNode.new(
          page:     page,
          per_page: per_page,
          cursor:   p[:cursor],
          strategy: p[:cursor].present? ? :cursor : :offset
        )
      end
    end
  end
end
