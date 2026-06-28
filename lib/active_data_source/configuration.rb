# frozen_string_literal: true

module ActiveDataSource
  # Configuration holds all global settings for the gem.
  # Adapters are loaded lazily when first accessed.
  #
  # @example
  #   ActiveDataSource.configure do |config|
  #     config.pagination    = :pagy
  #     config.search        = :ransack
  #     config.authorization = :pundit
  #     config.serializer    = :blueprinter
  #     config.multi_tenancy = :acts_as_tenant
  #   end
  class Configuration
    PAGINATION_ADAPTERS    = %i[pagy kaminari will_paginate offset cursor].freeze
    SEARCH_ADAPTERS        = %i[ransack searchkick pg_search meilisearch elasticsearch none].freeze
    AUTHORIZATION_ADAPTERS = %i[pundit cancancan none].freeze
    SERIALIZER_ADAPTERS    = %i[blueprinter jsonapi_serializer active_model_serializer jbuilder none].freeze
    TENANCY_ADAPTERS       = %i[acts_as_tenant apartment none].freeze
    RESPONSE_FORMATS       = %i[json json_api graphql].freeze

    attr_accessor :pagination,
                  :search,
                  :authorization,
                  :serializer,
                  :multi_tenancy,
                  :response_format,
                  :default_page_size,
                  :maximum_page_size,
                  :default_sort_direction,
                  :include_root,
                  :camelize_keys,
                  :rescue_from_forbidden,
                  :rescue_from_not_found,
                  :current_user_method,
                  :current_tenant_method,
                  :logger

    def initialize
      @pagination            = :pagy
      @search                = :ransack
      @authorization         = :none
      @serializer            = :none
      @multi_tenancy         = :none
      @response_format       = :json
      @default_page_size     = 25
      @maximum_page_size     = 200
      @default_sort_direction = :asc
      @include_root          = false
      @camelize_keys         = false
      @rescue_from_forbidden = true
      @rescue_from_not_found = true
      @current_user_method   = :current_user
      @current_tenant_method = :current_tenant
      @logger                = (defined?(Rails) && Rails.respond_to?(:logger)) ? Rails.logger : Logger.new($stdout)
    end

    # Validates the configuration — call after configure block.
    # @raise [ArgumentError] if any adapter value is invalid
    def validate!
      assert_valid!(:pagination, pagination, PAGINATION_ADAPTERS)
      assert_valid!(:search, search, SEARCH_ADAPTERS)
      assert_valid!(:authorization, authorization, AUTHORIZATION_ADAPTERS)
      assert_valid!(:serializer, serializer, SERIALIZER_ADAPTERS)
      assert_valid!(:multi_tenancy, multi_tenancy, TENANCY_ADAPTERS)
      assert_valid!(:response_format, response_format, RESPONSE_FORMATS)

      raise ArgumentError, "default_page_size must be > 0"     unless default_page_size.to_i > 0
      raise ArgumentError, "maximum_page_size must be > 0"     unless maximum_page_size.to_i > 0
      raise ArgumentError, "maximum_page_size >= default_page_size" \
        unless maximum_page_size.to_i >= default_page_size.to_i

      self
    end

    # Returns a frozen duplicate of this config for safe sharing across threads.
    # @return [Configuration]
    def freeze_and_validate!
      validate!
      freeze
    end

    # Human-readable summary.
    def inspect
      "#<#{self.class.name} " \
        "pagination=#{pagination} search=#{search} authorization=#{authorization} " \
        "serializer=#{serializer} multi_tenancy=#{multi_tenancy} " \
        "response_format=#{response_format} " \
        "default_page_size=#{default_page_size} maximum_page_size=#{maximum_page_size}>"
    end

    private

    def assert_valid!(key, value, allowed)
      return if allowed.include?(value)

      raise ArgumentError, "Invalid #{key} adapter: #{value.inspect}. " \
                           "Allowed values: #{allowed.join(', ')}"
    end
  end
end
