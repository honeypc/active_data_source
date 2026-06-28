# frozen_string_literal: true

module ActiveDataSource
  module DSL
    # DSL::Serialization configures the serializer for this resource.
    #
    # @example
    #   class UserResource < ActiveDataSource::Resource
    #     serializer UserSerializer
    #     serializer_options dasherize: false
    #   end
    module Serialization
      extend ActiveSupport::Concern

      included do
        class_attribute :_ads_serializer,         instance_writer: false, default: nil
        class_attribute :_ads_serializer_options, instance_writer: false, default: {}
        class_attribute :_ads_default_page_size,  instance_writer: false, default: nil
        class_attribute :_ads_maximum_page_size,  instance_writer: false, default: nil
        class_attribute :_ads_exportable,         instance_writer: false, default: false
        class_attribute :_ads_importable,         instance_writer: false, default: false
        class_attribute :_ads_cacheable,          instance_writer: false, default: false
        class_attribute :_ads_broadcastable,      instance_writer: false, default: false
        class_attribute :_ads_readonly,           instance_writer: false, default: false
        class_attribute :_ads_broadcast_channel,  instance_writer: false, default: nil
        class_attribute :_ads_cache_ttl,          instance_writer: false, default: 5.minutes
      end

      class_methods do
        # Set the serializer class (Blueprinter view class, JSONAPI::Serializer, AMS, etc.)
        #
        # @param klass [Class]
        def serializer(klass = nil)
          if klass
            self._ads_serializer = klass
          else
            _ads_serializer
          end
        end

        # Pass additional options to the serializer.
        #
        # @param opts [Hash]
        def serializer_options(**opts)
          self._ads_serializer_options = opts
        end

        # Override the default page size for this resource.
        #
        # @param size [Integer]
        def default_page_size(size = nil)
          return _ads_default_page_size if size.nil?

          self._ads_default_page_size = size.to_i
        end

        # Override the maximum allowed page size for this resource.
        #
        # @param size [Integer]
        def maximum_page_size(size = nil)
          return _ads_maximum_page_size if size.nil?

          self._ads_maximum_page_size = size.to_i
        end

        # Mark this resource as exportable (enables the `export` action).
        def exportable(value = true)
          self._ads_exportable = value
        end

        # Mark this resource as importable (enables the `import` action).
        def importable(value = true)
          self._ads_importable = value
        end

        # Enable response caching for index/show.
        #
        # @param ttl [ActiveSupport::Duration, Integer] cache TTL
        def cacheable(ttl = 5.minutes)
          self._ads_cacheable   = true
          self._ads_cache_ttl   = ttl
        end

        # Enable Turbo/ActionCable broadcasting after mutations.
        #
        # @param channel [String, nil] custom channel name
        def broadcastable(channel: nil)
          self._ads_broadcastable     = true
          self._ads_broadcast_channel = channel
        end

        # Mark this resource as read-only (disables create/update/destroy).
        def readonly(value = true)
          self._ads_readonly = value
        end

        # Returns true if mutations are disabled.
        def readonly?
          _ads_readonly
        end

        # Returns true if broadcasting is enabled.
        def broadcastable?
          _ads_broadcastable
        end

        # Returns true if caching is enabled.
        def cacheable?
          _ads_cacheable
        end

        # Effective page size — falls back to global config.
        def effective_page_size
          _ads_default_page_size || ActiveDataSource.configuration.default_page_size
        end

        # Effective maximum page size — falls back to global config.
        def effective_maximum_page_size
          _ads_maximum_page_size || ActiveDataSource.configuration.maximum_page_size
        end
      end
    end
  end
end
