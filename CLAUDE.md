# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose

`application_import` is a Ruby gem (Rails engine) that imports tabular files (CSV; XLSX planned) into Active Record models from a YAML definition per import. The full option reference is `README.md`; annotated definitions are in `examples/`.

## Stack

Ruby 3.4.13 (rbenv, `.ruby-version`), Rails / Active Record 8.x, `activerecord-import` (bulk insert/upsert), `csv`, Zeitwerk. Specs: RSpec (`rspec-rails`) against PostgreSQL 17 through the `spec/dummy` Rails app.

## Commands

```bash
docker compose up -d db              # PostgreSQL (port from .env)
bundle exec rspec                    # all specs (creates/prepares application_import_test)
bundle exec rspec spec/integration/users_import_spec.rb:40   # single example by line
bundle exec rspec --only-failures    # rerun failures (state in tmp/rspec_examples.txt)
bundle exec rubocop                  # lint (CI uses `-f github`)
bundle exec bundle-audit check --update
gem build application_import.gemspec

cd spec/dummy && bin/rails db:prepare && bin/rails console   # run the sample app
```

## Layout

- `lib/application_import.rb` requires the dependencies, sets up the gem's own Zeitwerk loader (`Zeitwerk::Loader.for_gem`) and loads `lib/application_import/engine.rb` only when Rails is present (the engine file is ignored by the loader so eager loading works without Rails). The engine clears cached definitions on every code reload (`to_prepare`).
- The lib reads `Rails.root` (config path, definition paths), `Rails.logger`, `Rails.env`, `Rails.error`, so it needs a Rails app at runtime.
- `spec/dummy`: sample Rails app (Active Record only, `config.root` set explicitly). `app/models/user.rb`, `config/imports/users.yml`, `app/validators/imports/users/blocked_email_domain_validator.rb` (custom row validator), `db/migrate` + `db/schema.rb`. DB settings: `config/database.yml` from `DB_HOST/DB_PORT/DB_USERNAME/DB_PASSWORD` (or `DATABASE_URL`); the repository `.env` is loaded through dotenv, real ENV wins.
- CI (`.github/workflows/ci.yml`): `scan_ruby` (bundle-audit), `lint` (rubocop), `test` (Zeitwerk eager load, `gem build`, rspec on Postgres 17).

## Code style (RuboCop)

- `.rubocop.yml` only wires layers: `rubocop-rails-omakase` → `standard` / `standard-performance` / `standard-rails` → plugins `rubocop-rails`, `rubocop-rspec`, `rubocop-performance`. **All project rules go in `.rubocop.custom.yml`**, one section per department with separate Enabled / Disabled groups.
- Gem-inheritance precedence between Omakase and Standard is not reliable, so every conflict is decided explicitly in `.rubocop.custom.yml`. Result: Omakase spacing (`[ a ]`, `{ a: 1 }`, `foo { }`), double quotes, Standard indentation/semicolon/return rules, Metrics enabled with RuboCop default thresholds.
- Omakase disables whole departments; `.rubocop.custom.yml` re-enables them. Removing that block breaks RuboCop with a `Lint/Syntax` error.
- `standard` pins RuboCop to 1.91.x; `ruby-lsp-rspec` is pinned `~> 0.1.29` (which keeps `prism` at 1.x) so Bundler doesn't fall back to an ancient `ruby-lsp`. Update these together.
- Editors (VSCode/Cursor, `.vscode/`) format and lint through Ruby LSP with the `rubocop` formatter, i.e. the same `.rubocop.yml`. Do not switch it to `standard` — that addon ignores `.rubocop.yml` and fights the Omakase spacing.

## Testing conventions

- `.rspec` requires `spec_helper`, which boots `spec/dummy`, runs `db:prepare` on the test DB (creates it, loads `spec/dummy/db/schema.rb`) and loads `spec/support/**/*.rb`. Spec files need no `require` line.
- Lib unit specs in `spec/application_import/` mirror `lib/application_import/`; they build temporary tables / `stub_const` models, never the dummy `users` table. End-to-end specs of the sample import live in `spec/integration/`.
- Random order (`--seed` to reproduce), `disable_monkey_patching!` (use `RSpec.describe`), `focus: true` filtering, transactional examples, `file_fixture` from `spec/fixtures/files`.

## Claude Code setup

- `.claude/settings.json` registers the `dotclaude` marketplace (github `phantien133/dotclaude`) and enables the `rails-api@dotclaude` plugin (skills such as `rails-best-practices-core`, `rails-testing`, `postgres-patterns`; explicit-invoke skills `/rails-migrations`, `/rails-security-multitenancy`, `/rails-jobs`, `/rails-webhooks`, `/dhh`; commands `/feature-dev`, `/prp-plan`).
- Hooks are copied into `.claude/hooks/` (version-stable, wired via `${CLAUDE_PROJECT_DIR}`): `suggest-compact`, `pre-bash-commit-quality` (conventional-commit check; does not lint `.rb`), `block-no-verify` (blocks `git commit --no-verify`), `pre-compact`, `desktop-notify`, `cost-tracker`. After upgrading the plugin, run `/setup-dotclaude-preset-hooks` to refresh the copies or toggle hooks.
- Commit messages use Conventional Commits (`chore:`, `feat:`, `fix:` ...).
