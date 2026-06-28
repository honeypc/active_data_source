# frozen_string_literal: true

module ActiveDataSource
  module Adapters
    # ActiveModelSerializer (AMS) adapter.
    module ActiveModelSerializer
      class << self
        # Serialize records using AMS.
        #
        # @param records  [ActiveRecord::Base, Array, ActiveRecord::Relation]
        # @param resource [Class]
        # @param context  [Query::Context]
        # @return [Hash, Array<Hash>]
        def serialize(records, resource, context = nil)
          require "active_model_serializers"

          serializer_class = resource._ads_serializer

          if records.respond_to?(:each) && !records.is_a?(Hash)
            ActiveModelSerializers::SerializableResource.new(
              records,
              each_serializer: serializer_class,
              **build_options(resource, context)
            ).as_json
          else
            ActiveModelSerializers::SerializableResource.new(
              records,
              serializer: serializer_class,
              **build_options(resource, context)
            ).as_json
          end
        end

        private

        def build_options(resource, context)
          opts = resource._ads_serializer_options.dup
          opts[:fields] = context.fields.fields.map(&:to_sym) if context&.fields_selected?
          opts
        end
      end
    end
  end
end
