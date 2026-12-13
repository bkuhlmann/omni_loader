# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name = "omni_loader"
  spec.version = "0.0.0"
  spec.authors = ["Brooke Kuhlmann"]
  spec.email = ["brooke@alchemists.io"]
  spec.homepage = "https://alchemists.io/projects/omni_loader"
  spec.summary = "A monadic loader of multiple data formats."
  spec.license = "Hippocratic-2.1"

  spec.metadata = {
    "bug_tracker_uri" => "https://github.com/bkuhlmann/omni_loader/issues",
    "changelog_uri" => "https://alchemists.io/projects/omni_loader/versions",
    "homepage_uri" => "https://alchemists.io/projects/omni_loader",
    "funding_uri" => "https://github.com/sponsors/bkuhlmann",
    "label" => "Omni Loader",
    "rubygems_mfa_required" => "true",
    "source_code_uri" => "https://github.com/bkuhlmann/omni_loader"
  }

  spec.signing_key = Gem.default_key_path
  spec.cert_chain = [Gem.default_cert_path]

  spec.required_ruby_version = ">= 4.1"

  spec.add_dependency "core", "~> 4.0"
  spec.add_dependency "dry-monads", "~> 1.11"
  spec.add_dependency "refinements", "~> 15.0"
  spec.add_dependency "zeitwerk", "~> 2.8"

  spec.extra_rdoc_files = Dir["README*", "LICENSE*"]
  spec.files = Dir["*.gemspec", "lib/**/*"]
end
