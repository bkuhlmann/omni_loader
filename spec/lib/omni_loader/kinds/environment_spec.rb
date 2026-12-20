# frozen_string_literal: true

require "spec_helper"

RSpec.describe OmniLoader::Kinds::Environment do
  subject(:kind) { described_class.new }

  let(:attributes) { {"HOME" => "/Users/test", "USER" => "test"} }

  describe "#call" do
    it "answers default hash" do
      kind = described_class.new with: attributes
      expect(kind.call).to be_success("home" => "/Users/test", "user" => "test")
    end

    it "answers custom hash" do
      expect(kind.call("ONE" => 1)).to be_success({"one" => 1})
    end

    it "answers overridden hash" do
      kind = described_class.new with: {"ONE" => 1}
      expect(kind.call("TWO" => 2)).to be_success({"two" => 2})
    end
  end
end
