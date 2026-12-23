# frozen_string_literal: true

require "spec_helper"

RSpec.describe OmniLoader do
  describe ".loader" do
    it "eager loads" do
      expectation = proc { described_class.loader.eager_load force: true }
      expect(&expectation).not_to raise_error
    end

    it "answers unique tag" do
      expect(described_class.loader.tag).to eq("omni_loader")
    end
  end

  describe ".new" do
    it "answers a container" do
      expect(described_class.new).to be_a(OmniLoader::Container)
    end

    it "uses custom container" do
      loader = described_class.new Hash
      loader[:test] = "test"

      expect(loader).to eq(test: "test")
    end
  end
end
