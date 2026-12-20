# frozen_string_literal: true

require "spec_helper"

RSpec.describe OmniLoader::Kinds::Hash do
  subject(:kind) { described_class.new }

  describe "#call" do
    it "answers empty hash by default" do
      expect(kind.call).to be_success({})
    end

    it "answers default hash" do
      kind = described_class.new with: {one: 1}
      expect(kind.call).to be_success(one: 1)
    end

    it "answers custom hash" do
      expect(kind.call({one: 1, two: 2, three: 3})).to be_success(one: 1, two: 2, three: 3)
    end

    it "answers overridden hash" do
      kind = described_class.new with: {one: 1}
      expect(kind.call({two: 2})).to be_success(two: 2)
    end

    it "answers merged hash" do
      expect(kind.call({one: 1}, two: 2)).to be_success(one: 1, two: 2)
    end

    it "doesn't mutate original hash" do
      original = {one: 1}
      kind.call original, two: 2

      expect(original).to eq(one: 1)
    end
  end
end
