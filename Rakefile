# frozen_string_literal: true

require "bundler/gem_tasks"
require "rspec/core/rake_task"
require "rubocop/rake_task"

RSpec::Core::RakeTask.new(:spec) do |t|
  t.rspec_opts = "--format progress --color"
end

RuboCop::RakeTask.new

namespace :active_data_source do
  desc "Run full test suite with coverage"
  task test: :spec

  desc "Run benchmarks"
  task :benchmark do
    Dir["benchmarks/**/*.rb"].each { |f| ruby f }
  end
end

task default: %i[spec rubocop]
