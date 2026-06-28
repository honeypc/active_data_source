# frozen_string_literal: true

ActiveDataSource.configure do |config|
  config.pagination    = :pagy
  config.search        = :ransack
  config.authorization = :none          # Set to :pundit to enable
  config.serializer    = :blueprinter
  config.multi_tenancy = :none          # Set to :acts_as_tenant to enable
  config.response_format = :json

  config.default_page_size = 25
  config.maximum_page_size = 100
end
