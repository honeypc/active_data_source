# frozen_string_literal: true

module ActiveDataSource
  module DSL
    # DSL::Filterable declares which fields may be used in filter parameters
    # and restricts which operators are permitted per field.
    #
    # @example
    #   class UserResource < ActiveDataSource::Resource
    #     filterable :status, :organization_id
    #     filterable :created_at, operators: [:gt, :lt, :between]
    #     allowed_filters :status, :organization_id, :created_at
    #   end
    module Filterable
      extend ActiveSupport::Concern

      included do
        class_attribute :_ads_filterable_fields,  instance_writer: false, default: {}
        class_attribute :_ads_allowed_filters,     instance_writer: false, default: []
      end

      class_methods do
        # Declare one or more fields as filterable.
        #
        # @param fields  [Array<Symbol>] field names
        # @param operators [Array<Symbol>, nil] restrict to these operators (nil = all)
        # @param scope    [Symbol, Proc, nil] custom scope method on model
        def filterable(*fields, operators: nil, scope: nil)
          fields.flatten.each do |field|
            _ads_filterable_fields[field.to_sym] = {
              operators: operators ? operators.map(&:to_sym) : nil,
              scope: scope
            }
          end
          # Also add to allowed list automatically
          self._ads_allowed_filters = (_ads_allowed_filters + fields.map(&:to_sym)).uniq
        end

        # Explicitly restrict which filters are allowed (allowlist).
        # Useful when you want filterable to store metadata but restrict actual API access.
        #
        # @param fields [Array<Symbol>]
        def allowed_filters(*fields)
          self._ads_allowed_filters = fields.flatten.map(&:to_sym).uniq
        end

        # Returns configuration for a specific filterable field.
        #
        # @param field [Symbol]
        # @return [Hash, nil]
        def filterable_config_for(field)
          _ads_filterable_fields[field.to_sym]
        end

        # Returns true if the field is allowed for filtering.
        #
        # @param field [Symbol]
        # @return [Boolean]
        def filter_allowed?(field)
          _ads_allowed_filters.include?(field.to_sym)
        end
      end
    end
  end
end
