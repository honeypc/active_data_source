# frozen_string_literal: true

require "spec_helper"
require_relative "../../support/shared_contexts"

RSpec.describe ActiveDataSource::Query::SearchParser do
  subject(:parser) { described_class.new(UserResource) }

  describe "#parse" do
    context "with blank input" do
      it { expect(parser.parse(nil)).to be_nil }
      it { expect(parser.parse("")).to be_nil }
      it { expect(parser.parse("  ")).to be_nil }
    end

    context "with a search term" do
      it "returns a SearchNode with the term and searchable fields" do
        node = parser.parse("john")
        expect(node).to be_a(ActiveDataSource::Query::SearchNode)
        expect(node.term).to eq("john")
        expect(node.fields).to include("name", "email")
      end
    end

    context "when the resource is not searchable" do
      it "raises an error" do
        expect do
          described_class.new(OrganizationResource).parse("test")
        end.to raise_error(ActiveDataSource::Errors::Base, /not searchable/)
      end
    end
  end
end
