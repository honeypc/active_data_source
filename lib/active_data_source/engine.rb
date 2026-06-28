# frozen_string_literal: true

module ActiveDataSource
  # Rails Engine — hooks ActiveDataSource into the Rails lifecycle.
  # Provides initializers, autoloading, and route helpers.
  class Engine < ::Rails::Engine
    isolate_namespace ActiveDataSource

    # Load the gem's autoloadable paths via Zeitwerk (Rails 7+)
    initializer "active_data_source.autoload_paths", before: :load_config_initializers do |app|
      app.config.autoload_paths += Dir[root.join("lib/active_data_source/{**}/")]
    end

    # Validate configuration after all initializers have run
    initializer "active_data_source.validate_configuration", after: :load_config_initializers do
      ActiveDataSource.configuration.validate! if ActiveDataSource.configured?
    rescue ArgumentError => e
      raise "ActiveDataSource configuration error: #{e.message}"
    end

    # Ensure controller helpers are included automatically
    initializer "active_data_source.action_controller" do
      ActiveSupport.on_load(:action_controller_base) do
        include ActiveDataSource::ControllerHelpers if defined?(ActiveDataSource::ControllerHelpers)
      end
    end

    # Expose ActiveSupport::Notifications events
    initializer "active_data_source.notifications" do
      ActiveSupport::Notifications.subscribe(/\Aactive_data_source\./) do |name, start, finish, _id, payload|
        duration = ((finish - start) * 1000).round(2)
        ActiveDataSource.configuration.logger&.debug(
          "[ActiveDataSource] #{name} | #{duration}ms | #{payload.inspect}"
        )
      end
    end
  end
end
