# frozen_string_literal: true

require "spec_helper"

RSpec.describe OmniLoader::Kinds::YAML do
  using Refinements::Pathname

  subject(:kind) { described_class.new }

  include_context "with temporary directory"

  describe "#call" do
    let(:path) { temp_dir.join "test.yml" }

    it "answers default" do
      path.write "name: test"
      kind = described_class.new with: path

      expect(kind.call).to be_success("name" => "test")
    end

    it "answers hash with valid path" do
      path.write "name: test"
      expect(kind.call(path)).to be_success("name" => "test")
    end

    it "answers hash with valid content" do
      expect(kind.call("name: test")).to be_success("name" => "test")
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
      expect(kind.call(path.touch)).to be_failure(
        "Invalid content: nil, empty, or malformed. Using fallback."
      )
    end

    it "fails with I/O error" do
      path.touch
      allow(path).to receive(:read).and_raise IOError, "Danger!"

      expect(kind.call(path)).to be_failure("Invalid path: #{path.to_s.inspect}.")
    end

    it "fails with whitespace content" do
      expect(kind.call("\t\r\n")).to be_failure(
        "Invalid syntax. (<unknown>): found character that cannot start any token while " \
        "scanning for the next token at line 1 column 1."
      )
    end

    it "fails with invalid content" do
      expect(kind.call(path.write("Danger!"))).to be_failure(
        "Invalid content: nil, empty, or malformed. Using fallback."
      )
    end

    it "fails with invalid alias" do
      path.write <<~CONTENT
        &danger
        - *danger
      CONTENT

      expect(kind.call(path)).to be_failure("Aliases are disabled, please remove.")
    end

    it "fails with invalid content type" do
      path.write ":name: test"

      expect(kind.call(path)).to be_failure(
        "Invalid type, tried to load unspecified class: Symbol."
      )
    end

    it "fails with invalid syntax" do
      path.write "danger: %<value>s is invalid"

      expect(kind.call(path)).to be_failure(
        "Invalid syntax. (<unknown>): found character that cannot start any token while " \
        "scanning for the next token at line 1 column 9."
      )
    end

    it "fails with encoding error" do
      content = "{\"name\":\"caf\xE9\"}".dup.force_encoding Encoding::US_ASCII

      expect(kind.call(content)).to be_failure(
        "Invalid syntax. (<unknown>): invalid trailing UTF-8 octet at line 1 column 1."
      )
    end
  end
end
