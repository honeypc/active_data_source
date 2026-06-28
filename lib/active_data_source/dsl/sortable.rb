# frozen_string_literal: true

module ActiveDataSource
  module DSL
    # DSL::Sortable declares which fields may be used for ordering results.
    #
    # @example
    #   class UserResource < ActiveDataSource::Resource
    #     sortable :name, :created_at, :email
    #     default_sort :created_at, direction: :desc
    #     allowed_sorts :name, :created_at
    #   end
    module Sortable
      extend ActiveSupport::Concern

      included do
        class_attribute :_ads_sortable_fields,   instance_writer: false, default: []
        class_attribute :_ads_allowed_sorts,      instance_writer: false, default: []
        class_attribute :_ads_default_sort_field, instance_writer: false, default: nil
        class_attribute :_ads_default_sort_dir,   instance_writer: false, default: :asc
      end

      class_methods do
        # Declare one or more fields as sortable.
        #
        # @param fields [Array<Symbol>]
        def sortable(*fields)
          normalized = fields.flatten.map(&:to_sym)
          self._ads_sortable_fields = (_ads_sortable_fields + normalized).uniq
          self._ads_allowed_sorts   = (_ads_allowed_sorts + normalized).uniq
        end

        # Explicitly set the allowed sort allowlist (replaces auto-built list).
        #
        # @param fields [Array<Symbol>]
        def allowed_sorts(*fields)
          self._ads_allowed_sorts = fields.flatten.map(&:to_sym).uniq
        end

        # Set the default sort applied when no sort param is given.
        #
        # @param field     [Symbol] field name
        # @param direction [Symbol] :asc or :desc
        def default_sort(field, direction: :asc)
          raise ArgumentError, "direction must be :asc or :desc" unless %i[asc desc].include?(direction)

          self._ads_default_sort_field = field.to_sym
          self._ads_default_sort_dir   = direction
        end

        # Returns true if sorting by this field is allowed.
        #
        # @param field [Symbol]
        # @return [Boolean]
        def sort_allowed?(field)
          _ads_allowed_sorts.include?(field.to_sym)
        end
      end
    end
  end
end
