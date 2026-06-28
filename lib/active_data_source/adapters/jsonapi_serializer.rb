# frozen_string_literal: true

module ActiveDataSource
  module Adapters
    # jsonapi-serializer adapter.
    # Produces JSON:API compliant output.
    module JsonapiSerializer
      class << self
        # Serialize records using jsonapi-serializer.
        #
        # @param records  [ActiveRecord::Relation, Array, Object]
        # @param resource [Class]
        # @param context  [Query::Context]
        # @return [Hash]
        def serialize(records, resource, context = nil)
          require "jsonapi/serializer"

          serializer_class = resource._ads_serializer
          raise Errors::Base, "No serializer defined on #{resource.name}" unless serializer_class

          options = build_options(resource, context)

          serializer_class.new(records, options).serializable_hash
        end

        private

        def build_options(resource, context)
          opts = resource._ads_serializer_options.dup

          # Include requested associations
          if context&.including?
            opts[:include] = context.includes.associations.map(&:to_sym)
          end

          # Sparse fieldsets
          if context&.fields_selected?
            opts[:fields] = { resource.resource_name.to_sym => context.fields.fields.map(&:to_sym) }
          end

          opts
        end
      end
    end
  end
end
