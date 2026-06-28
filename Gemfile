# frozen_string_literal: true

source "https://rubygems.org"

gemspec

# Development & testing helpers
group :development, :test do
  gem "rails",             ">= 7.1"
  gem "activerecord",      ">= 7.1"
  gem "sqlite3",           ">= 2.1"

  # Adapters (for integration tests)
  gem "ransack",           ">= 4.0"
  gem "pagy",              ">= 7.0"
  gem "kaminari",          ">= 1.2"
  gem "pundit",            ">= 2.3"
  gem "cancancan",         ">= 3.5"
  gem "acts_as_tenant",    ">= 0.6"
  gem "blueprinter",       ">= 1.0"
  gem "jsonapi-serializer","~> 2.2"

  gem "pry-byebug"
end
