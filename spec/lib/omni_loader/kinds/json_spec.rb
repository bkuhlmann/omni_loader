# frozen_string_literal: true

require "spec_helper"

RSpec.describe OmniLoader::Kinds::JSON do
  using Refinements::Pathname

  subject(:kind) { described_class.new }

  include_context "with temporary directory"

  describe "#initialize" do
    it "is frozen" do
      expect(kind.frozen?).to be(true)
    end
  end

  describe "#call" do
    let(:path) { temp_dir.join "test.json" }

    it "answers default" do
      path.write({name: "test"}.to_json)
      kind = described_class.new with: path

      expect(kind.call).to be_success("name" => "test")
    end

    it "answers hash with valid path" do
      path.write({name: "test"}.to_json)
      expect(kind.call(path)).to be_success("name" => "test")
    end

    it "answers hash with valid content" do
      expect(kind.call({name: "test"}.to_json)).to be_success("name" => "test")
    end

    it "answers fallback with invalid path" do
      expect(kind.call(path)).to be_success({})
    end

    it "answers fallback when directory" do
      expect(kind.call(temp_dir)).to be_success({})
    end

    it "answers fallback when nil" do
      expect(kind.call(nil)).to be_success({})
    end

    it "answers fallback with unknown object" do
      expect(kind.call(Object.new)).to be_success({})
    end

    it "fails with empty file" do
      expect(kind.call(path.touch)).to be_failure(%(Invalid content: "".))
    end

    it "fails with I/O error" do
      path.touch
      allow(path).to receive(:read).and_raise IOError, "Danger!"

      expect(kind.call(path)).to be_failure("Invalid path: #{path.to_s.inspect}.")
    end

    it "fails with whitespace content" do
      expect(kind.call("\t\r\n")).to be_failure(%(Invalid content: "".))
    end

    it "fails with invalid content" do
      expect(kind.call("Danger!")).to be_failure(%(Invalid content: "Danger!".))
    end

    it "fails with invalid string encoding" do
      content = "test\xFF".dup.force_encoding "UTF-8"
      expect(kind.call(content)).to be_failure(%(Invalid content: "test?".))
    end

    it "fails with invalid payload encoding" do
      content = "{\"name\":\"caf\xE9\"}".dup.force_encoding Encoding::US_ASCII
      expect(kind.call(content)).to be_failure(%(Invalid encoding: "\\"\\\\xE9\\" on US-ASCII".))
    end
  end
end
