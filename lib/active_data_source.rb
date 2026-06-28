# frozen_string_literal: true

require "active_support"
require "active_support/core_ext"

require "active_data_source/version"
require "active_data_source/configuration"

# DSL modules
require "active_data_source/dsl/model"
require "active_data_source/dsl/filterable"
require "active_data_source/dsl/sortable"
require "active_data_source/dsl/searchable"
require "active_data_source/dsl/includes"
require "active_data_source/dsl/fields"
require "active_data_source/dsl/relations"
require "active_data_source/dsl/authorization"
require "active_data_source/dsl/serialization"

# Resource
require "active_data_source/resource"

# Query engine
require "active_data_source/query/nodes"
require "active_data_source/query/operators"
require "active_data_source/query/filter_parser"
require "active_data_source/query/sort_parser"
require "active_data_source/query/search_parser"
require "active_data_source/query/include_parser"
require "active_data_source/query/field_parser"
require "active_data_source/query/group_parser"
require "active_data_source/query/aggregate_parser"
require "active_data_source/query/context"
require "active_data_source/query/builder"
require "active_data_source/query/pipeline"

# Errors
require "active_data_source/errors/base"
require "active_data_source/errors/validation"
require "active_data_source/errors/authorization"

# Request / Response
require "active_data_source/request"
require "active_data_source/response"
require "active_data_source/renderer"

# Responders
require "active_data_source/responders/json"
require "active_data_source/responders/json_api"
require "active_data_source/responders/graphql"

# Controller
require "active_data_source/controller"

# Broadcasting
require "active_data_source/broadcasting/turbo_stream"
require "active_data_source/broadcasting/action_cable"

# Testing helpers (only loaded in test environments)
require "active_data_source/testing/matchers"  if defined?(RSpec)
require "active_data_source/testing/factories"  if defined?(FactoryBot)

# Rails Engine (loaded only when Rails is present)
require "active_data_source/engine" if defined?(Rails::Engine)

# =============================================================================
# Public API
# =============================================================================
module ActiveDataSource
  class << self
    # Access the global configuration object.
    # @return [ActiveDataSource::Configuration]
    def configuration
      @configuration ||= Configuration.new
    end

    # Check whether configure has been explicitly called.
    # @return [Boolean]
    def configured?
      @configured == true
    end

    # Configure the gem.
    #
    # @example
    #   ActiveDataSource.configure do |config|
    #     config.pagination    = :pagy
    #     config.authorization = :pundit
    #   end
    #
    # @yieldparam config [ActiveDataSource::Configuration]
    def configure
      @configured = true
      yield(configuration)
    end

    # Reset to defaults — useful in tests.
    def reset!
      @configuration = Configuration.new
      @configured    = false
    end

    # Load an optional adapter by name. Called internally when an adapter is
    # requested via configuration. Raises if the adapter gem is not available.
    #
    # @param type [Symbol] adapter category (:pagination, :search, etc.)
    # @param name [Symbol] adapter name (:pagy, :ransack, etc.)
    # @return [Module] the adapter module
    def load_adapter(type, name)
      adapter_path = "active_data_source/adapters/#{name}"
      require adapter_path
      adapter_const_name = "ActiveDataSource::Adapters::#{name.to_s.camelize}"
      adapter_const_name.constantize
    rescue LoadError => e
      raise LoadError, "ActiveDataSource #{type} adapter '#{name}' failed to load. " \
                       "Make sure the '#{name}' gem is in your Gemfile. Original error: #{e.message}"
    end
  end
end
