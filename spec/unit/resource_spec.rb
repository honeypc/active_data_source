# frozen_string_literal: true

require "spec_helper"
require_relative "../support/shared_contexts"

RSpec.describe ActiveDataSource::Resource do
  describe ".schema" do
    subject(:schema) { UserResource.schema }

    it "includes the resource name" do
      expect(schema[:resource]).to eq("UserResource")
    end

    it "lists filterable fields" do
      expect(schema[:filterable]).to include(:status, :organization_id, :age)
    end

    it "lists sortable fields" do
      expect(schema[:sortable]).to include(:name, :email, :created_at)
    end

    it "lists searchable fields" do
      expect(schema[:searchable]).to include(:name, :email)
    end

    it "lists includable associations" do
      expect(schema[:includable]).to include(:organization)
    end

    it "includes field definitions" do
      expect(schema[:fields]).to be_an(Array)
      status_field = schema[:fields].find { |f| f[:name] == :status }
      expect(status_field).not_to be_nil
      expect(status_field[:type]).to eq(:select)
      expect(status_field[:options]).to include("active")
    end

    it "includes pagination settings" do
      expect(schema[:pagination][:default_page_size]).to eq(10)
      expect(schema[:pagination][:maximum_page_size]).to eq(100)
    end

    it "includes flags" do
      expect(schema[:flags][:exportable]).to be(true)
      expect(schema[:flags][:readonly]).to be(false)
    end
  end

  describe "DSL matchers" do
    it { expect(UserResource).to be_filterable_by(:status) }
    it { expect(UserResource).to be_filterable_by(:name).with_operator(:contains) }
    it { expect(UserResource).to be_sortable_by(:name) }
    it { expect(UserResource).to be_searchable }
    it { expect(UserResource).to allow_including(:organization) }
    it { expect(UserResource).not_to be_filterable_by(:email) }
    it { expect(UserResource).not_to be_sortable_by(:status) }
  end

  describe ".build_context" do
    let(:params) do
      {
        "filter"   => { "status" => { "eq" => "active" } },
        "sort"     => "-created_at",
        "page"     => "2",
        "per_page" => "10"
      }
    end

    subject(:context) { UserResource.build_context(params) }

    it "returns a Query::Context" do
      expect(context).to be_a(ActiveDataSource::Query::Context)
    end

    it "parses filters" do
      expect(context.filters.first.operator).to eq(:eq)
      expect(context.filters.first.value).to eq("active")
    end

    it "parses sorts" do
      expect(context.sorts.first.field).to eq("created_at")
      expect(context.sorts.first.direction).to eq(:desc)
    end

    it "parses pagination" do
      expect(context.pagination.page).to eq(2)
      expect(context.pagination.per_page).to eq(10)
    end
  end

  describe "computed_field" do
    it "computes a value from a record" do
      user = User.new(name: "Alice", email: "alice@example.com")
      field_def = UserResource._ads_fields[:display_name]
      expect(field_def.compute(user)).to eq("Alice <alice@example.com>")
    end
  end

  describe ".resource_name" do
    it "returns pluralized underscored name" do
      expect(UserResource.resource_name).to eq("users")
    end
  end
end
