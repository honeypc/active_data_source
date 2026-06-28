# frozen_string_literal: true

module ActiveDataSource
  module Testing
    # FactoryBot shared traits and helpers for testing ActiveDataSource resources.
    #
    # Include in your FactoryBot configuration:
    #   FactoryBot.definition_file_paths += [ActiveDataSource::Testing::Factories.path]
    module Factories
      # Path to the shared factories directory.
      # @return [String]
      def self.path
        File.expand_path("../../../spec/factories", __dir__)
      end

      # Returns a params hash simulating a valid ADS request.
      #
      # @example
      #   params = ActiveDataSource::Testing::Factories.ads_params(
      #     filter: { status: { eq: "active" } },
      #     sort:   "-created_at",
      #     page:   1,
      #     per_page: 10
      #   )
      #
      # @param filter    [Hash]
      # @param sort      [String]
      # @param search    [String]
      # @param include   [String]
      # @param fields    [String]
      # @param page      [Integer]
      # @param per_page  [Integer]
      # @return [HashWithIndifferentAccess]
      def self.ads_params(filter: nil, sort: nil, search: nil, include: nil, fields: nil,
                          page: 1, per_page: 25, **extra)
        {
          filter:   filter,
          sort:     sort,
          search:   search,
          include:  include,
          fields:   fields,
          page:     page,
          per_page: per_page
        }.merge(extra).compact.with_indifferent_access
      end
    end
  end
end
