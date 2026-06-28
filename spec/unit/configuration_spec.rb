# frozen_string_literal: true

require "spec_helper"

RSpec.describe ActiveDataSource::Configuration do
  subject(:config) { described_class.new }

  describe "defaults" do
    it { expect(config.pagination).to eq(:pagy) }
    it { expect(config.search).to eq(:ransack) }
    it { expect(config.authorization).to eq(:none) }
    it { expect(config.serializer).to eq(:none) }
    it { expect(config.multi_tenancy).to eq(:none) }
    it { expect(config.response_format).to eq(:json) }
    it { expect(config.default_page_size).to eq(25) }
    it { expect(config.maximum_page_size).to eq(200) }
  end

  describe "#validate!" do
    it "accepts valid adapter names" do
      config.pagination = :kaminari
      config.search     = :pg_search
      expect { config.validate! }.not_to raise_error
    end

    it "raises on invalid pagination adapter" do
      config.pagination = :foobar
      expect { config.validate! }.to raise_error(ArgumentError, /Invalid pagination/)
    end

    it "raises when maximum_page_size < default_page_size" do
      config.default_page_size = 50
      config.maximum_page_size = 10
      expect { config.validate! }.to raise_error(ArgumentError, /maximum_page_size/)
    end
  end

  describe "ActiveDataSource.configure" do
    it "yields the configuration object" do
      ActiveDataSource.configure do |c|
        c.pagination    = :kaminari
        c.authorization = :pundit
      end

      expect(ActiveDataSource.configuration.pagination).to eq(:kaminari)
      expect(ActiveDataSource.configuration.authorization).to eq(:pundit)
    end

    it "sets configured? to true" do
      ActiveDataSource.configure { |_c| }
      expect(ActiveDataSource.configured?).to be(true)
    end
  end

  describe "ActiveDataSource.reset!" do
    it "resets configuration to defaults" do
      ActiveDataSource.configure { |c| c.pagination = :kaminari }
      ActiveDataSource.reset!
      expect(ActiveDataSource.configuration.pagination).to eq(:pagy)
      expect(ActiveDataSource.configured?).to be(false)
    end
  end
end
