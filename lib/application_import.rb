require "csv"
require "pathname"
require "yaml"
require "concurrent/map"
require "active_support"
require "active_support/core_ext"
require "active_record"
require "activerecord-import"
require "zeitwerk"

loader = Zeitwerk::Loader.for_gem
# The engine needs Rails: loaded below only inside a Rails app, never eager loaded.
loader.ignore("#{__dir__}/application_import/engine.rb")
loader.setup

require_relative "application_import/engine" if defined?(Rails::Engine)

module ApplicationImport
  CONFIGURATION_LOCK = Mutex.new
  DEFINITIONS = Concurrent::Map.new

  class << self
    def configuration
      @configuration || CONFIGURATION_LOCK.synchronize { @configuration ||= Configuration.new.load_settings }
    end

    def logger
      configuration.logger
    end

    def configure
      yield configuration
      clear_definitions!
    end

    # Drops the configuration; the next access rebuilds it (re-reading the settings file).
    def reset_configuration!
      CONFIGURATION_LOCK.synchronize { @configuration = nil }
      clear_definitions!
    end

    # `source` is an import name (config_path/<name>.yml) or a definition file path
    # (Pathname, or a String ending in .yml/.yaml; relative to Rails.root).
    # Loads outside the cache's lock (YAML IO, class resolution, schema reads must not
    # serialize other loads or deadlock on a nested call); the first stored wins. Never
    # nil: if the cache is cleared meanwhile, the definition just loaded is returned.
    def definition(source)
      return load_definition(source) unless cache_definitions?

      key = Definition.locate(source).last.to_s
      DEFINITIONS.fetch(key) do
        loaded = load_definition(source)
        DEFINITIONS.put_if_absent(key, loaded) || loaded
      end
    end

    def load_definition(source)
      path = Definition.locate(source).last
      logger&.debug { "[ApplicationImport] loading definition #{source} from #{path}" }
      Definition.load(source)
    end

    def clear_definitions!
      DEFINITIONS.clear
    end

    def cache_definitions?
      configuration.cache_definitions?
    end

    # `logger:` overrides the configured logger for this run only.
    # dry_run: every step runs except the write (no transaction, nothing written).
    def run(definition_or_name, file, filename: nil, context: {}, runner: nil, logger: nil, dry_run: false)
      definition = definition_or_name.is_a?(Definition) ? definition_or_name : definition(definition_or_name)
      runner_class = ClassResolver.resolve!(runner, base: Runner, default: Runner, error: Errors::InvalidRunnerError)
      runner_class.new(definition, Source.build(file, filename:), context:, logger: logger || self.logger, dry_run:).call
    end
  end
end
