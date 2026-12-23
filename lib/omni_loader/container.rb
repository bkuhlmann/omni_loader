# frozen_string_literal: true

require "dry/monads"
require "refinements/array"
require "securerandom"

module OmniLoader
  # The application container.
  class Container
    include Dry::Monads[:result]

    using Refinements::Array

    def initialize mapping: {environment: :Environment, hash: :Hash, json: :JSON, yaml: :YAML},
                   randomizer: SecureRandom
      @mapping = mapping
      @randomizer = randomizer
      @collection = {}
    end

    def register(object, as: nil, **)
      setup(object, as, **)
      self
    end

    def resolve name
      collection.fetch(name.to_s) { proc { Failure "Unregistered loader: #{name}." } }
    end

    alias [] resolve

    def remove name
      collection.delete name.to_s
      self
    end

    def to_a = collection.values

    def to_h = collection.dup

    private

    attr_reader :mapping, :randomizer, :collection

    def setup(object, as, **)
      name = (as || randomizer.uuid).to_s

      case object
        when String, Symbol then store (as || object).to_s, find(object, **)
        else store name, object.new(**)
      end
    rescue NoMethodError
      collection[name] = proc { Failure "Invalid loader, cannot initialize: #{object.inspect}." }
    end

    def find(name, **)
      kind = mapping.fetch name.to_sym do |key|
        return proc do
          Failure "Unknown default loader: #{key.inspect}. Use: #{mapping.keys.to_usage :or}."
        end
      end

      OmniLoader::Kinds.const_get(kind).new(**)
    end

    def store(name, instance) = (collection[name] = instance unless collection.key? name)
  end
end
