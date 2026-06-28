# frozen_string_literal: true

module ActiveDataSource
  # Resource is the central definition class. Subclass it once per domain object
  # and declare filtering, sorting, searching, includes, fields, authorization,
  # and serialization in one place.
  #
  # @example
  #   class UserResource < ActiveDataSource::Resource
  #     model User
  #
  #     searchable  :name, :email
  #     sortable    :name, :created_at
  #     filterable  :status, :organization_id
  #     includable  :organization, :roles
  #     serializer  UserSerializer
  #
  #     field :status do
  #       type :select
  #       options User.statuses.keys
  #       required true
  #     end
  #
  #     default_sort :created_at, direction: :desc
  #     default_page_size 25
  #   end
  class Resource
    include DSL::Model
    include DSL::Filterable
    include DSL::Sortable
    include DSL::Searchable
    include DSL::Includes
    include DSL::Fields
    include DSL::Relations
    include DSL::Authorization
    include DSL::Serialization

    class_attribute :_ads_allowed_groups,     instance_writer: false, default: []
    class_attribute :_ads_allowed_aggregates, instance_writer: false, default: []

    class << self
      # Declare allowed grouping fields.
      #
      # @param fields [Array<Symbol>]
      def allowed_groups(*fields)
        self._ads_allowed_groups = fields.flatten.map(&:to_sym).uniq
      end

      # Declare allowed aggregate functions.
      # Format: :count, :"sum:salary", :"avg:age"
      #
      # @param aggs [Array<Symbol, String>]
      def allowed_aggregates(*aggs)
        self._ads_allowed_aggregates = aggs.flatten.map(&:to_s)
      end

      # Build a query context from a raw params hash (typically from a controller).
      #
      # @param params    [ActionController::Parameters, Hash]
      # @param user      [Object, nil] current_user
      # @param tenant    [Object, nil] current_tenant
      # @return [Query::Context]
      def build_context(params, user: nil, tenant: nil)
        Query::Builder.new(self).build(params, user: user, tenant: tenant)
      end

      # Execute the full query pipeline against the resource's model scope.
      #
      # @param context [Query::Context]
      # @return [Query::Result]
      def execute(context)
        Query::Pipeline.new(self, context).call
      end

      # Returns the JSON schema for this resource.
      #
      # @return [Hash]
      def schema
        {
          resource: name,
          model: _ads_model&.name,
          fields: _ads_fields.values.map(&:to_schema_hash),
          relations: _ads_relations.values.map(&:to_schema_hash),
          filterable: _ads_filterable_fields.keys,
          sortable: _ads_sortable_fields,
          searchable: _ads_searchable_fields,
          includable: _ads_includable,
          allowed_filters: _ads_allowed_filters,
          allowed_sorts: _ads_allowed_sorts,
          allowed_includes: _ads_allowed_includes,
          allowed_fields: _ads_allowed_fields,
          allowed_groups: _ads_allowed_groups,
          allowed_aggregates: _ads_allowed_aggregates,
          default_sort: {
            field: _ads_default_sort_field,
            direction: _ads_default_sort_dir
          }.compact,
          pagination: {
            default_page_size: effective_page_size,
            maximum_page_size: effective_maximum_page_size
          },
          flags: {
            exportable: _ads_exportable,
            importable: _ads_importable,
            cacheable: _ads_cacheable,
            broadcastable: _ads_broadcastable,
            readonly: _ads_readonly
          }
        }.compact
      end

      # @return [String]
      def resource_name
        name.demodulize.sub(/Resource\z/, "").underscore.pluralize
      end
    end
  end
end
