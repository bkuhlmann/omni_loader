# frozen_string_literal: true

require "core"
require "dry/monads"

module OmniLoader
  module Kinds
    # The root class for all kinds.
    class Base
      include Dry::Monads[:result]

      def initialize with: nil, fallback: Core::EMPTY_HASH
        @default = with
        @fallback = fallback
        freeze
      end

      def call content = default
        fail AbstractMethodError,
             "`#{self.class}##{__method__} #{method(__method__).parameters}` must be implemented."
      end

      protected

      attr_reader :default, :fallback
    end
  end
end
