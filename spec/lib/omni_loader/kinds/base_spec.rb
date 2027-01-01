# frozen_string_literal: true

require "spec_helper"

RSpec.describe OmniLoader::Kinds::Base do
  subject(:kind) { described_class.new }

  describe "#initialize" do
    it "assigns default" do
      kind = described_class.new with: :test
      expect(kind.inspect).to include("@default=:test")
    end

    it "assigns fallback" do
      kind = described_class.new fallback: {test: :example}
      expect(kind.inspect).to include("@fallback={test: :example}")
    end

    it "is frozen" do
      expect(kind.frozen?).to be(true)
    end
  end

  describe "#call" do
    it "fails when not implemented" do
      expectation = proc { kind.call }

      expect(&expectation).to raise_error(
        AbstractMethodError,
        "`OmniLoader::Kinds::Base#call [[:opt, :content]]` must be implemented."
      )
    end
  end
end
