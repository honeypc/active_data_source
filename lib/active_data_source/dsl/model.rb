# frozen_string_literal: true

module ActiveDataSource
  module DSL
    # DSL::Model associates an ActiveRecord model class with the Resource.
    # It also introspects the model's column types for schema generation.
    #
    # @example
    #   class UserResource < ActiveDataSource::Resource
    #     model User
    #   end
    module Model
      extend ActiveSupport::Concern

      included do
        class_attribute :_ads_model, instance_writer: false
      end

      class_methods do
        # Set or get the associated ActiveRecord model.
        #
        # @param klass [Class, nil] ActiveRecord model class
        # @return [Class] the associated model
        def model(klass = nil)
          if klass
            unless klass.respond_to?(:arel_table)
              raise ArgumentError, "#{klass} does not appear to be an ActiveRecord model"
            end

            self._ads_model = klass
          else
            _ads_model || infer_model
          end
        end

        # Infer the model class from the resource class name.
        # e.g. UserResource → User
        def infer_model
          name.sub(/Resource\z/, "").constantize
        rescue NameError
          raise ArgumentError,
                "Cannot infer model from #{name}. Explicitly call `model MyModel` in the resource."
        end

        # Returns the model's column definitions for schema generation.
        # @return [Hash{String => ActiveRecord::ConnectionAdapters::Column}]
        def model_columns
          return {} unless _ads_model.respond_to?(:columns_hash)

          _ads_model.columns_hash
        rescue StandardError
          {}
        end

        # Returns association reflections on the model.
        def model_reflections
          return {} unless _ads_model.respond_to?(:reflect_on_all_associations)

          _ads_model.reflect_on_all_associations.index_by(&:name)
        rescue StandardError
          {}
        end
      end
    end
  end
end
