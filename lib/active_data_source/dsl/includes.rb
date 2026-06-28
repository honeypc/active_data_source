# frozen_string_literal: true

module ActiveDataSource
  module DSL
    # DSL::Includes declares which associations may be side-loaded via the
    # `include` query parameter.
    #
    # @example
    #   class UserResource < ActiveDataSource::Resource
    #     includable :organization, :roles
    #     default_includes :organization
    #     allowed_includes :organization, :roles, :projects
    #   end
    module Includes
      extend ActiveSupport::Concern

      included do
        class_attribute :_ads_includable,        instance_writer: false, default: []
        class_attribute :_ads_default_includes,  instance_writer: false, default: []
        class_attribute :_ads_allowed_includes,  instance_writer: false, default: []
        class_attribute :_ads_maximum_includes,  instance_writer: false, default: 5
      end

      class_methods do
        # Declare associations that can be included.
        #
        # @param associations [Array<Symbol>]
        def includable(*associations)
          normalized = associations.flatten.map(&:to_sym)
          self._ads_includable       = (_ads_includable + normalized).uniq
          self._ads_allowed_includes = (_ads_allowed_includes + normalized).uniq
        end

        # Set includes that are always applied to every query.
        #
        # @param associations [Array<Symbol>]
        def default_includes(*associations)
          self._ads_default_includes = associations.flatten.map(&:to_sym)
        end

        # Explicitly restrict which includes are allowed.
        #
        # @param associations [Array<Symbol>]
        def allowed_includes(*associations)
          self._ads_allowed_includes = associations.flatten.map(&:to_sym).uniq
        end

        # Maximum number of includes a client may request per call.
        #
        # @param count [Integer]
        def maximum_includes(count)
          self._ads_maximum_includes = count.to_i
        end

        # Returns true if including this association is permitted.
        #
        # @param association [Symbol]
        # @return [Boolean]
        def include_allowed?(association)
          _ads_allowed_includes.include?(association.to_sym)
        end
      end
    end
  end
end
