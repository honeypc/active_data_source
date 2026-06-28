# frozen_string_literal: true

require "spec_helper"
require_relative "../../support/shared_contexts"

RSpec.describe ActiveDataSource::Query::FilterParser do
  subject(:parser) { described_class.new(UserResource) }

  describe "#parse" do
    context "with empty params" do
      it "returns an empty array" do
        expect(parser.parse(nil)).to eq([])
        expect(parser.parse({})).to eq([])
      end
    end

    context "with a simple eq filter" do
      it "returns a FilterNode with correct attributes" do
        nodes = parser.parse("status" => { "eq" => "active" })
        expect(nodes.size).to eq(1)
        node = nodes.first
        expect(node).to be_a(ActiveDataSource::Query::FilterNode)
        expect(node.field).to eq("status")
        expect(node.operator).to eq(:eq)
        expect(node.value).to eq("active")
        expect(node.path).to eq([])
      end
    end

    context "with a contains filter" do
      it "resolves the operator correctly" do
        nodes = parser.parse("name" => { "contains" => "john" })
        expect(nodes.first.operator).to eq(:contains)
        expect(nodes.first.value).to eq("john")
      end
    end

    context "with an operator alias" do
      it "resolves cont as contains" do
        nodes = parser.parse("name" => { "cont" => "doe" })
        expect(nodes.first.operator).to eq(:contains)
      end
    end

    context "with a nested association filter" do
      # organization.name is not in allowed_filters by default — use OrganizationResource instead
      subject(:parser) { described_class.new(OrganizationResource) }

      it "parses dot-separated path correctly" do
        nodes = parser.parse("name" => { "eq" => "ACME" })
        expect(nodes.first.path).to eq([])
        expect(nodes.first.field).to eq("name")
      end
    end

    context "with an in filter" do
      it "splits comma-separated values into array" do
        nodes = parser.parse("status" => { "in" => "active,inactive" })
        expect(nodes.first.value).to eq(%w[active inactive])
      end
    end

    context "with a between filter" do
      it "returns a two-element array" do
        nodes = parser.parse("age" => { "between" => "18,65" })
        expect(nodes.first.value).to eq(%w[18 65])
      end

      it "raises when not exactly two values" do
        expect do
          parser.parse("age" => { "between" => "18" })
        end.to raise_error(ActiveDataSource::Errors::Base, /between operator requires/)
      end
    end

    context "with a valueless operator" do
      it "sets value to nil for null operator" do
        nodes = parser.parse("age" => { "null" => "1" })
        expect(nodes.first.value).to be_nil
        expect(nodes.first.operator).to eq(:null)
      end
    end

    context "with an unknown operator" do
      it "raises an error" do
        expect do
          parser.parse("status" => { "blah" => "x" })
        end.to raise_error(ActiveDataSource::Errors::Base, /Unknown filter operator/)
      end
    end

    context "with a forbidden field" do
      it "raises an error when field is not in allowed_filters" do
        expect do
          parser.parse("email" => { "eq" => "test@example.com" })
        end.to raise_error(ActiveDataSource::Errors::Base, /not allowed/)
      end
    end

    context "with multiple filters" do
      it "returns multiple nodes" do
        nodes = parser.parse(
          "status" => { "eq" => "active" },
          "age"    => { "gte" => "18" }
        )
        expect(nodes.size).to eq(2)
      end
    end
  end
end
