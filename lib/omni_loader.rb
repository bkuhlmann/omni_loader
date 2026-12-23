# frozen_string_literal: true

require "zeitwerk"

Zeitwerk::Loader.new.then do |loader|
  loader.inflector.inflect "json" => "JSON", "yaml" => "YAML"
  loader.tag = File.basename __FILE__, ".rb"
  loader.push_dir __dir__
  loader.setup
end

# Main namespace.
module OmniLoader
  def self.loader registry = Zeitwerk::Registry
    @loader ||= registry.loaders.each.find do |loader|
      loader.tag == File.basename(__FILE__, ".rb")
    end
  end

  def self.new(container = Container) = container.new
end
