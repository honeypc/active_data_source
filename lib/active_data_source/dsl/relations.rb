# frozen_string_literal: true

module ActiveDataSource
  module DSL
    # DSL::Relations declares the relationships between resources.
    # These are used for JSON:API `relationships` and schema introspection.
    #
    # @example
    #   class UserResource < ActiveDataSource::Resource
    #     belongs_to :organization, resource: OrganizationResource
    #     has_many   :roles,        resource: RoleResource
    #     has_one    :profile,      resource: ProfileResource
    #   end
    module Relations
      extend ActiveSupport::Concern

      included do
        class_attribute :_ads_relations, instance_writer: false, default: {}
      end

      class_methods do
        # Declare a belongs_to relationship.
        #
        # @param name     [Symbol]
        # @param resource [Class, nil] the related resource class
        # @param opts     [Hash]       :foreign_key, :class_name, :optional
        def belongs_to(name, resource: nil, **opts)
          register_relation(name, :belongs_to, resource, opts)
        end

        # Declare a has_many relationship.
        #
        # @param name     [Symbol]
        # @param resource [Class, nil]
        # @param opts     [Hash]
        def has_many(name, resource: nil, **opts) # rubocop:disable Naming/PredicateName
          register_relation(name, :has_many, resource, opts)
        end

        # Declare a has_one relationship.
        #
        # @param name     [Symbol]
        # @param resource [Class, nil]
        # @param opts     [Hash]
        def has_one(name, resource: nil, **opts) # rubocop:disable Naming/PredicateName
          register_relation(name, :has_one, resource, opts)
        end

        # Returns all relation definitions.
        # @return [Hash{Symbol => RelationDefinition}]
        def relations
          _ads_relations
        end

        private

        def register_relation(name, kind, resource_class, opts)
          _ads_relations[name.to_sym] = RelationDefinition.new(
            name: name.to_sym,
            kind: kind,
            resource_class: resource_class,
            **opts
          )
        end
      end

      # --------------------------------------------------------------------------
      # RelationDefinition — stores relationship metadata.
      # --------------------------------------------------------------------------
      class RelationDefinition
        attr_reader :name, :kind, :resource_class, :foreign_key, :class_name, :optional

        def initialize(name:, kind:, resource_class: nil, foreign_key: nil, class_name: nil, optional: false)
          @name           = name
          @kind           = kind
          @resource_class = resource_class
          @foreign_key    = foreign_key
          @class_name     = class_name
          @optional       = optional
        end

        def many?
          kind == :has_many
        end

        def to_schema_hash
          {
            name: name,
            kind: kind,
            resource: resource_class&.name,
            foreign_key: foreign_key,
            optional: optional
          }.compact
        end
      end
    end
  end
end
