ENV["RAILS_ENV"] = "test"

require_relative "dummy/config/environment"
require "rspec/rails"

# Creates the test database on the first run and loads spec/dummy/db/schema.rb
# whenever it changed.
ActiveRecord::Tasks::DatabaseTasks.prepare_all

GEM_ROOT = Pathname.new(File.expand_path("..", __dir__))

Dir[File.join(__dir__, "support/**/*.rb")].sort.each { |file| require file }

RSpec.configure do |config|
  config.fixture_paths = [ File.join(__dir__, "fixtures") ]
  config.use_transactional_fixtures = true
  config.include ActiveSupport::Testing::TimeHelpers

  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end
  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end
  config.shared_context_metadata_behavior = :apply_to_host_groups
  config.filter_run_when_matching :focus
  config.example_status_persistence_file_path = "tmp/rspec_examples.txt"
  config.disable_monkey_patching!
  config.default_formatter = "doc" if config.files_to_run.one?
  config.order = :random
  Kernel.srand config.seed
end
