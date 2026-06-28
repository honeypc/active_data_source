# frozen_string_literal: true

module ActiveDataSource
  module DSL
    # DSL::Fields declares resource fields, computed fields, and sparse fieldsets.
    #
    # @example
    #   class UserResource < ActiveDataSource::Resource
    #     field :id
    #     field :name
    #     field :email
    #
    #     field :status do
    #       type :select
    #       options User.statuses.keys
    #       required true
    #       default "active"
    #     end
    #
    #     computed_field :full_name do |record|
    #       "#{record.first_name} #{record.last_name}"
    #     end
    #
    #     allowed_fields :id, :name, :email, :status
    #   end
    module Fields
      extend ActiveSupport::Concern

      included do
        class_attribute :_ads_fields,         instance_writer: false, default: {}
        class_attribute :_ads_allowed_fields, instance_writer: false, default: []
      end

      class_methods do
        # Declare a resource field with optional metadata block.
        #
        # @param name   [Symbol] field name
        # @param opts   [Hash]   optional type, required, default, read_only, write_only
        # @param block  [Proc]   DSL block for rich field metadata
        def field(name, **opts, &block)
          field_def = FieldDefinition.new(name.to_sym, opts)
          field_def.instance_eval(&block) if block
          _ads_fields[name.to_sym] = field_def
          _ads_allowed_fields << name.to_sym unless _ads_allowed_fields.include?(name.to_sym)
        end

        # Declare a computed field backed by a callable.
        #
        # @param name  [Symbol] field name
        # @param proc  [Proc]   receives (record) and returns the computed value
        # @param block [Proc]   alias for proc
        def computed_field(name, proc = nil, &block)
          callable = proc || block
          raise ArgumentError, "computed_field :#{name} requires a callable" unless callable

          field_def = FieldDefinition.new(name.to_sym, computed: true, callable: callable)
          _ads_fields[name.to_sym] = field_def
        end

        # Explicitly restrict which fields a client may request via `fields=`.
        #
        # @param field_names [Array<Symbol>]
        def allowed_fields(*field_names)
          self._ads_allowed_fields = field_names.flatten.map(&:to_sym).uniq
        end

        # Returns true if the client may request this field.
        #
        # @param field [Symbol]
        # @return [Boolean]
        def field_allowed?(field)
          _ads_allowed_fields.empty? || _ads_allowed_fields.include?(field.to_sym)
        end
      end

      # ---------------------------------------------------------------------------
      # FieldDefinition — stores metadata for a single field.
      # ---------------------------------------------------------------------------
      class FieldDefinition
        VALID_TYPES = %i[
          string text integer float decimal boolean date datetime time
          select multi_select radio checkbox file image json array
        ].freeze

        attr_reader :name, :options_list

        def initialize(name, opts = {})
          @name         = name
          @field_type   = opts[:type]
          @required     = opts.fetch(:required, false)
          @default      = opts[:default]
          @read_only    = opts.fetch(:read_only, false)
          @write_only   = opts.fetch(:write_only, false)
          @computed     = opts.fetch(:computed, false)
          @callable     = opts[:callable]
          @options_list = []
          @validations  = {}
          @description  = nil
          @placeholder  = nil
          @hidden       = false
          @sortable     = true
          @filterable   = true
        end

        # DSL methods available inside a field block

        def type(value = nil)
          return @field_type if value.nil?

          @field_type = value.to_sym
        end

        def required(value = nil)
          return @required if value.nil?

          @required = value
        end

        def default(value = nil)
          return @default if value.nil?

          @default = value
        end

        def options(value = nil)
          return @options_list if value.nil?

          @options_list = Array(value)
        end

        def read_only(value = nil)
          return @read_only if value.nil?

          @read_only = value
        end

        def write_only(value = nil)
          return @write_only if value.nil?

          @write_only = value
        end

        def description(value = nil)
          return @description if value.nil?

          @description = value
        end

        def placeholder(value = nil)
          return @placeholder if value.nil?

          @placeholder = value
        end

        def hidden(value = nil)
          return @hidden if value.nil?

          @hidden = value
        end

        def validates(**rules)
          @validations.merge!(rules)
        end

        # Compute the field value for a record (only for computed fields).
        # @param record [Object]
        def compute(record)
          raise "#{name} is not a computed field" unless @computed

          @callable.call(record)
        end

        def computed?
          @computed
        end

        def read_only?
          @read_only
        end

        def write_only?
          @write_only
        end

        def required?
          @required
        end

        # Returns a hash for use in the schema endpoint.
        def to_schema_hash
          {
            name: name,
            type: @field_type,
            required: @required,
            default: @default,
            read_only: @read_only,
            write_only: @write_only,
            computed: @computed,
            options: @options_list.presence,
            description: @description,
            placeholder: @placeholder,
            hidden: @hidden,
            validations: @validations.presence
          }.compact
        end
      end
    end
  end
end
