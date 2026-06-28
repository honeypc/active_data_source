# frozen_string_literal: true

module ActiveDataSource
  module Broadcasting
    # ActionCable broadcasting adapter.
    # Broadcasts mutation events as JSON payloads over ActionCable channels.
    module ActionCable
      class << self
        # Broadcast a record creation.
        #
        # @param record   [ActiveRecord::Base]
        # @param resource [Class]
        def broadcast_create(record, resource)
          broadcast(resource, "create", record)
        end

        # Broadcast a record update.
        #
        # @param record   [ActiveRecord::Base]
        # @param resource [Class]
        def broadcast_update(record, resource)
          broadcast(resource, "update", record)
        end

        # Broadcast a record deletion.
        #
        # @param record   [ActiveRecord::Base]
        # @param resource [Class]
        def broadcast_destroy(record, resource)
          broadcast(resource, "destroy", record)
        end

        private

        def broadcast(resource, event, record)
          channel = resource._ads_broadcast_channel || "#{resource.resource_name}_channel"
          payload = {
            event:    event,
            resource: resource.resource_name,
            id:       record.id,
            data:     record.as_json
          }
          ::ActionCable.server.broadcast(channel, payload)
        rescue StandardError => e
          ActiveDataSource.configuration.logger&.error(
            "[ActiveDataSource::Broadcasting::ActionCable] broadcast failed: #{e.message}"
          )
        end
      end
    end
  end
end
