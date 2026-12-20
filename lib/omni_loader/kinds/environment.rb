# frozen_string_literal: true

module OmniLoader
  module Kinds
    # Loads environment attributes with optional filtering.
    class Environment < Base
      def initialize with: ENV
        super
      end

      def call(content = default) = Success content.to_h.transform_keys(&:downcase)
    end
  end
end
