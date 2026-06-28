# frozen_string_literal: true

module ActiveDataSource
  module DSL
    # DSL::Searchable declares which fields are included in full-text search.
    #
    # @example
    #   class UserResource < ActiveDataSource::Resource
    #     searchable :name, :email
    #     allowed_search :name, :email, :bio
    #   end
    module Searchable
      extend ActiveSupport::Concern

      included do
        class_attribute :_ads_searchable_fields, instance_writer: false, default: []
        class_attribute :_ads_allowed_search,     instance_writer: false, default: []
      end

      class_methods do
        # Declare fields to include in search.
        #
        # @param fields [Array<Symbol>]
        def searchable(*fields)
          normalized = fields.flatten.map(&:to_sym)
          self._ads_searchable_fields = (_ads_searchable_fields + normalized).uniq
          self._ads_allowed_search    = (_ads_allowed_search + normalized).uniq
        end

        # Explicitly restrict which fields can be searched.
        #
        # @param fields [Array<Symbol>]
        def allowed_search(*fields)
          self._ads_allowed_search = fields.flatten.map(&:to_sym).uniq
        end

        # Returns true if search is configured for this resource.
        #
        # @return [Boolean]
        def searchable?
          _ads_searchable_fields.any?
        end
      end
    end
  end
end
