# frozen_string_literal: true

module ActiveDataSource
  module Query
    # SearchParser converts the `search` parameter into a SearchNode.
    #
    # @example
    #   search=john  →  SearchNode.new(term: "john", fields: [:name, :email])
    class SearchParser
      # @param resource [Class] Resource class
      def initialize(resource)
        @resource = resource
      end

      # Parse the `search` query param value.
      #
      # @param raw_search [String, nil]
      # @return [SearchNode, nil]
      def parse(raw_search)
        return nil if raw_search.blank?

        term = raw_search.to_s.strip
        return nil if term.empty?

        raise Errors::Base, "#{@resource.name} is not searchable" unless @resource.searchable?

        SearchNode.new(term: term, fields: @resource._ads_searchable_fields.map(&:to_s))
      end
    end
  end
end
