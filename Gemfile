source "https://rubygems.org"

gemspec

# PostgreSQL for the spec/dummy app (specs create tables and upsert)
gem "pg", "~> 1.5"

group :development, :test do
  # Load .env into ENV for spec/dummy [https://github.com/bkeepers/dotenv]
  gem "dotenv"

  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"

  # Audits gems for known security defects
  gem "bundler-audit", require: false

  # Linting & code conventions (see .rubocop.yml for inheritance order)
  gem "rubocop-rails-omakase", require: false
  gem "standard", "~> 1.57", require: false
  gem "standard-performance", require: false
  gem "standard-rails", require: false
  gem "rubocop-performance", require: false
  gem "rubocop-rails", require: false
  gem "rubocop-rspec", require: false

  # Testing framework [https://github.com/rspec/rspec-rails]
  gem "rspec-rails", "~> 8.1"
end

group :development do
  # RSpec code lens / test explorer for Ruby LSP (VSCode, Cursor)
  gem "ruby-lsp-rspec", "~> 0.1.29", require: false
end
