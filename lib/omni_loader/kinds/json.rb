# frozen_string_literal: true

require "core"
require "json"

module OmniLoader
  module Kinds
    # Loads YAML attributes.
    class JSON < Base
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

      def parse content
        Success ::JSON.parse content
      rescue ::JSON::ParserError => error then content_failure error
      rescue EncodingError => error then encoding_failure error
      end

      def load_failure(path) = Failure "Invalid path: #{path.to_s.inspect}."

      def content_failure error
        message = error.message.force_encoding("UTF-8").scrub("?")
        token = message[/(?<token>'.+?')/, :token].to_s.tr "'", ""

        Failure "Invalid content: #{token.inspect}."
      end

      def encoding_failure(error) = Failure "Invalid encoding: #{error.message.inspect}."
    end
  end
end
