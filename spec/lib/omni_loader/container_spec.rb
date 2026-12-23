# frozen_string_literal: true

require "spec_helper"

RSpec.describe OmniLoader::Container do
  subject(:container) { described_class.new }

  describe "#register" do
    it "registers default environment" do
      container.register :environment
      expect(container[:environment]).to be_a(OmniLoader::Kinds::Environment)
    end

    it "registers default hash" do
      container.register :hash
      expect(container[:hash]).to be_a(OmniLoader::Kinds::Hash)
    end

    it "registers default JSON" do
      container.register :json
      expect(container[:json]).to be_a(OmniLoader::Kinds::JSON)
    end

    it "registers default YAML" do
      container.register :yaml
      expect(container[:yaml]).to be_a(OmniLoader::Kinds::YAML)
    end

    it "registers default as different name" do
      container.register :json, as: :test
      expect(container[:test]).to be_a(OmniLoader::Kinds::JSON)
    end

    it "registers custom kind with random name" do
      randomizer = class_double SecureRandom, uuid: "abc123"
      container = described_class.new(randomizer:)
      custom = Struct.new :test

      container.register custom

      expect(container.to_h).to eq("abc123" => custom.new)
    end

    it "registers custom kind with specific name" do
      custom = Struct.new :test
      container.register custom, as: :test

      expect(container[:test]).to eq(custom.new)
    end

    it "prevents override of duplicate name" do
      custom = Struct.new :test
      container.register custom, as: :test
      container.register :json, as: :test

      expect(container[:test]).to eq(custom.new)
    end

    it "answers itself when override is prevented" do
      container.register :json
      expect(container.register(:json)).to eq(container)
    end

    context "when invalid" do
      subject(:container) { described_class.new randomizer: }

      let(:randomizer) { class_double SecureRandom, uuid: "abc123" }

      it "answers failure with random name" do
        container.register Integer

        expect(container["abc123"].call).to be_failure(
          "Invalid loader, cannot initialize: Integer."
        )
      end

      it "answers failure with specific name" do
        container.register Integer, as: :test
        expect(container[:test].call).to be_failure("Invalid loader, cannot initialize: Integer.")
      end
    end

    it "answers failure with unknown kind" do
      container.register :bogus, as: :danger

      expect(container[:danger].call).to be_failure(
        "Unknown default loader: :bogus. Use: :environment, :hash, :json, or :yaml."
      )
    end

    it "answers itself" do
      expect(container.register(:json)).to eq(container)
    end
  end

  describe "#remove" do
    it "removes registered name" do
      container.register :json
      container.remove :json

      expect(container.to_h).to eq({})
    end

    it "ignores unknown name" do
      container.remove :bogus
      expect(container.to_h).to eq({})
    end

    it "answers itself" do
      expect(container.remove(:json)).to eq(container)
    end
  end

  shared_examples "a resolver" do |message|
    before { container.register :json }

    it "answers by string" do
      expect(container.public_send(message, "json")).to be_a(OmniLoader::Kinds::JSON)
    end

    it "answers by symbol" do
      expect(container.public_send(message, :json)).to be_a(OmniLoader::Kinds::JSON)
    end

    it "answers proc when unregistered" do
      expect(container.public_send(message, :bogus)).to be_a(Proc)
    end

    it "answers failure when unregistered" do
      result = container.public_send(message, :bogus).call
      expect(result).to be_failure("Unregistered loader: bogus.")
    end
  end

  describe "#resolve" do
    it_behaves_like "a resolver", :resolve
  end

  describe "#[]" do
    it_behaves_like "a resolver", :[]
  end

  describe "#to_a" do
    it "answers all registered objects" do
      container.register :json
      expect(container.to_a).to contain_exactly(kind_of(OmniLoader::Kinds::JSON))
    end
  end

  describe "#to_h" do
    it "answers all registered objects" do
      container.register :json
      expect(container.to_h).to match("json" => kind_of(OmniLoader::Kinds::JSON))
    end

    it "answers duplicates" do
      container.register :json
      expect(container.to_h).not_to equal(container.to_h)
    end
  end
end
