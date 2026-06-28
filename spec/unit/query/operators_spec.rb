# frozen_string_literal: true

require "spec_helper"

RSpec.describe ActiveDataSource::Query::Operators do
  describe ".resolve" do
    context "with canonical names" do
      it "resolves :eq" do
        expect(described_class.resolve("eq")).to eq(:eq)
      end

      it "resolves :contains" do
        expect(described_class.resolve("contains")).to eq(:contains)
      end

      it "resolves :between" do
        expect(described_class.resolve("between")).to eq(:between)
      end
    end

    context "with aliases" do
      it "resolves 'cont' to :contains" do
        expect(described_class.resolve("cont")).to eq(:contains)
      end

      it "resolves 'like' to :contains" do
        expect(described_class.resolve("like")).to eq(:contains)
      end

      it "resolves 'gteq' to :gte" do
        expect(described_class.resolve("gteq")).to eq(:gte)
      end

      it "resolves 'start' to :starts_with" do
        expect(described_class.resolve("start")).to eq(:starts_with)
      end

      it "resolves 'not_eq' to :neq" do
        expect(described_class.resolve("not_eq")).to eq(:neq)
      end
    end

    context "with an unknown operator" do
      it "raises an error" do
        expect { described_class.resolve("bogus") }.to raise_error(ActiveDataSource::Errors::Base)
      end
    end
  end

  describe ".valueless?" do
    it "returns true for :null" do
      expect(described_class.valueless?(:null)).to be(true)
    end

    it "returns true for :today" do
      expect(described_class.valueless?(:today)).to be(true)
    end

    it "returns false for :eq" do
      expect(described_class.valueless?(:eq)).to be(false)
    end
  end

  describe ".relative_date?" do
    it "returns true for :this_week" do
      expect(described_class.relative_date?(:this_week)).to be(true)
    end

    it "returns false for :eq" do
      expect(described_class.relative_date?(:eq)).to be(false)
    end
  end

  describe ".date_range_for" do
    it "returns a Range for :today" do
      range = described_class.date_range_for(:today)
      expect(range).to be_a(Range)
      expect(range.first).to eq(Date.current)
    end

    it "returns a Range for :this_month" do
      range = described_class.date_range_for(:this_month)
      expect(range.first).to eq(Date.current.beginning_of_month)
      expect(range.last).to eq(Date.current.end_of_month)
    end
  end

  describe ".all" do
    it "returns all canonical operator symbols" do
      ops = described_class.all
      expect(ops).to include(:eq, :neq, :contains, :in, :between, :null, :today)
    end
  end
end
