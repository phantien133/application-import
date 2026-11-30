require_relative "boot"

require "rails"
require "active_record/railtie"

Bundler.require(*Rails.groups)
require "application_import"

# DB settings from the repository .env (real ENV wins).
Dotenv.load(File.expand_path("../../../.env", __dir__)) if defined?(Dotenv)

# Sample app the gem runs in, as a Rails engine: a User model, its import definition
# (config/imports/users.yml) and a custom row validator (app/validators). Used by the
# specs and runnable on its own (bin/rails db:prepare, bin/rails console).
module Dummy
  class Application < Rails::Application
    config.root = File.expand_path("..", __dir__)
    config.load_defaults 8.1
    config.eager_load = false
    config.enable_reloading = false
    config.active_support.deprecation = :raise
  end
end
