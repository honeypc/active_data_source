# frozen_string_literal: true

module ActiveDataSource
  module Adapters
    # Blueprinter serializer adapter.
    # Renders records using a Blueprinter view.
    module Blueprinter
      class << self
        # Serialize a collection or single record.
        #
        # @param records  [ActiveRecord::Relation, Array, Object]
        # @param resource [Class]
        # @param context  [Query::Context]
        # @return [Hash, Array<Hash>]
        def serialize(records, resource, context = nil)
          require "blueprinter"

          serializer_class = resource._ads_serializer
          raise Errors::Base, "No serializer defined on #{resource.name}" unless serializer_class

          options = build_options(resource, context)

          if records.respond_to?(:each) && !records.is_a?(Hash)
            serializer_class.render_as_hash(records, **options)
          else
            serializer_class.render_as_hash(records, **options)
          end
        end

        private

        def build_options(resource, context)
          opts = resource._ads_serializer_options.dup

          # Pass sparse fieldset if requested
          if context&.fields_selected?
            opts[:only] = context.fields.fields.map(&:to_sym)
          end

          opts
        end
      end
    end
  end
end
