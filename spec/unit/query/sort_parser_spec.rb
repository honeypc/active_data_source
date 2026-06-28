# frozen_string_literal: true

require "spec_helper"
require_relative "../../support/shared_contexts"

RSpec.describe ActiveDataSource::Query::SortParser do
  subject(:parser) { described_class.new(UserResource) }

  describe "#parse" do
    context "with nil or blank" do
      it "returns default sort nodes" do
        nodes = parser.parse(nil)
        expect(nodes).to be_an(Array)
        # Default sort is :created_at desc
        expect(nodes.first&.field).to eq("created_at")
        expect(nodes.first&.direction).to eq(:desc)
      end
    end

    context "with ascending sort" do
      it "returns a SortNode with :asc direction" do
        nodes = parser.parse("name")
        expect(nodes.size).to eq(1)
        expect(nodes.first.field).to eq("name")
        expect(nodes.first.direction).to eq(:asc)
      end
    end

    context "with descending sort (leading dash)" do
      it "returns a SortNode with :desc direction" do
        nodes = parser.parse("-created_at")
        expect(nodes.first.field).to eq("created_at")
        expect(nodes.first.direction).to eq(:desc)
      end
    end

    context "with multiple fields" do
      it "returns multiple SortNodes in order" do
        nodes = parser.parse("-created_at,name")
        expect(nodes.size).to eq(2)
        expect(nodes[0].field).to eq("created_at")
        expect(nodes[0].direction).to eq(:desc)
        expect(nodes[1].field).to eq("name")
        expect(nodes[1].direction).to eq(:asc)
      end
    end

    context "with a forbidden sort field" do
      it "raises an error" do
        expect do
          parser.parse("status")  # status is not in allowed_sorts
        end.to raise_error(ActiveDataSource::Errors::Base, /not allowed/)
      end
    end

    context "with array input" do
      it "handles array of sort strings" do
        nodes = parser.parse(["-created_at", "name"])
        expect(nodes.size).to eq(2)
      end
    end
  end
end
