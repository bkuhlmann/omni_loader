# frozen_string_literal: true

require "core"

module OmniLoader
  module Kinds
    # Loads (wraps) attributes.
    class Hash < Base
      def initialize with: Core::EMPTY_HASH
        super
      end

      def call(content = default, **) = Success content.merge(**)
    end
  end
end
