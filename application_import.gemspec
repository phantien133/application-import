require_relative "lib/application_import/version"

Gem::Specification.new do |spec|
  spec.name = "application_import"
  spec.version = ApplicationImport::VERSION
  spec.authors = [ "Tyndall" ]
  spec.summary = "YAML-defined CSV imports into ActiveRecord models"
  spec.description = "Reads, checks, casts, validates and writes tabular files into ActiveRecord models " \
                     "from a YAML definition per import, with a configurable error policy."
  spec.homepage = "https://github.com/phantien133/application-import"
  spec.required_ruby_version = ">= 3.4"

  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir["lib/**/*.rb", "examples/*.yml", "README.md"]
  spec.require_paths = [ "lib" ]

  spec.add_dependency "activerecord", ">= 8.0", "< 9"
  spec.add_dependency "activerecord-import", "~> 3.0"
  spec.add_dependency "activesupport", ">= 8.0", "< 9"
  spec.add_dependency "concurrent-ruby", "~> 1.3"
  spec.add_dependency "csv", "~> 3.3"
  spec.add_dependency "railties", ">= 8.0", "< 9"
  spec.add_dependency "zeitwerk", "~> 2.6"
end
