module ApplicationImport
  # Hooks the gem into a Rails app (loaded automatically when Rails is present).
  class Engine < ::Rails::Engine
    # Loaded definitions hold resolved classes (handlers, validators, models): drop them
    # whenever the app reloads its code, so edited classes and YAML are picked up.
    config.to_prepare { ApplicationImport.clear_definitions! }
  end
end
