# frozen_string_literal: true

module ActiveDataSource
  module Broadcasting
    # TurboStream broadcasting adapter.
    # Broadcasts create/update/destroy events via Turbo::StreamsChannel.
    #
    # Requires turbo-rails gem.
    module TurboStream
      class << self
        # Broadcast a record creation.
        #
        # @param record   [ActiveRecord::Base]
        # @param resource [Class]
        def broadcast_create(record, resource)
          channel = channel_for(record, resource)
          ::Turbo::StreamsChannel.broadcast_prepend_to(
            channel,
            target:  target_for(resource),
            partial: partial_for(record, resource),
            locals:  { record: record }
          )
        rescue StandardError => e
          log_error("broadcast_create", e)
        end

        # Broadcast a record update.
        #
        # @param record   [ActiveRecord::Base]
        # @param resource [Class]
        def broadcast_update(record, resource)
          channel = channel_for(record, resource)
          ::Turbo::StreamsChannel.broadcast_replace_to(
            channel,
            target:  "#{dom_id(record)}",
            partial: partial_for(record, resource),
            locals:  { record: record }
          )
        rescue StandardError => e
          log_error("broadcast_update", e)
        end

        # Broadcast a record deletion.
        #
        # @param record   [ActiveRecord::Base]
        # @param resource [Class]
        def broadcast_destroy(record, resource)
          channel = channel_for(record, resource)
          ::Turbo::StreamsChannel.broadcast_remove_to(
            channel,
            target: "#{dom_id(record)}"
          )
        rescue StandardError => e
          log_error("broadcast_destroy", e)
        end

        private

        def channel_for(record, resource)
          resource._ads_broadcast_channel || resource.resource_name
        end

        def target_for(resource)
          resource.resource_name
        end

        def partial_for(record, resource)
          "#{resource.resource_name.singularize}/#{record.class.name.underscore}"
        end

        def dom_id(record)
          ActionView::RecordIdentifier.dom_id(record)
        rescue NameError
          "#{record.class.name.underscore}_#{record.id}"
        end

        def log_error(action, error)
          ActiveDataSource.configuration.logger&.error(
            "[ActiveDataSource::Broadcasting::TurboStream] #{action} failed: #{error.message}"
          )
        end
      end
    end
  end
end
