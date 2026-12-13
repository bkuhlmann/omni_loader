# frozen_string_literal: true

require "core"
require "refinements/string"
require "yaml"

module OmniLoader
  module Kinds
    # Loads YAML attributes.
    class YAML < Base
      using Refinements::String

      def initialize with: nil, fallback: Core::EMPTY_HASH
        @fallback = fallback
        super(with:)
      end

      def call content = default
        case content
          when Pathname then load content
          when String then parse content
          else Failure "Invalid content: #{content.class}. Use Pathname or String."
        end
      end

      private

      attr_reader :fallback

      def load path
        parse path.read
      rescue IOError then load_failure path
      rescue SystemCallError then Success fallback
      end

      def parse raw
        content = ::YAML.safe_load raw
        content.is_a?(::Hash) ? Success(content) : content_failure
      rescue Psych::AliasesNotEnabled then alias_failure
      rescue Psych::DisallowedClass => error then disallowed_failure error
      rescue Psych::SyntaxError => error then syntax_failure error
      end

      def load_failure(path) = Failure "Invalid path: #{path.to_s.inspect}."

      def content_failure = Failure "Invalid content: nil, empty, or malformed. Using fallback."

      def alias_failure = Failure "Aliases are disabled, please remove."

      def disallowed_failure(error) = Failure "Invalid type, #{error.message.down}."

      def syntax_failure(error) = Failure "Invalid syntax. #{error.message}."
    end
  end
end
