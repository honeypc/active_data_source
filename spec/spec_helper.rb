# frozen_string_literal: true

require "simplecov"
SimpleCov.start do
  add_filter "/spec/"
  add_filter "/vendor/"
  minimum_coverage 40
end

require "active_record"
require "active_support"
require "active_support/core_ext"

# Connect to an in-memory SQLite DB for tests
ActiveRecord::Base.establish_connection(adapter: "sqlite3", database: ":memory:")

# Create a minimal schema for specs
ActiveRecord::Schema.define do
  create_table :users, force: true do |t|
    t.string  :name
    t.string  :email
    t.string  :status,          default: "active"
    t.integer :age
    t.integer :organization_id
    t.timestamps
  end

  create_table :organizations, force: true do |t|
    t.string :name
    t.string :code
    t.timestamps
  end
end

# Minimal AR models for specs
class Organization < ActiveRecord::Base
  has_many :users
end

class User < ActiveRecord::Base
  belongs_to :organization, optional: true
  enum :status, { active: "active", inactive: "inactive", pending: "pending" }
  validates :name, :email, presence: true

  def self.ransackable_attributes(auth_object = nil)
    %w[id name email status age organization_id created_at updated_at]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[organization]
  end
end

require "active_data_source"

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.shared_context_metadata_behavior = :apply_to_host_groups
  config.filter_run_when_matching :focus
  config.disable_monkey_patching!
  config.warnings = true
  config.order = :random
  Kernel.srand(config.seed)

  # Include ADS testing matchers
  config.include ActiveDataSource::Testing::Matchers

  # Reset ADS configuration before each test
  config.before(:each) do
    ActiveDataSource.reset!
    ActiveDataSource.configure do |c|
      c.pagination = :none
      c.search     = :none
    end
  end

  # Wrap each test in a transaction and roll back
  config.around(:each) do |example|
    ActiveRecord::Base.transaction do
      example.run
      raise ActiveRecord::Rollback
    end
  end
end
