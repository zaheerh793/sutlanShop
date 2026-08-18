source "https://rubygems.org"

ruby "3.4.5"

gem "rails", "~> 8.1.2"

# The modern asset pipeline for Rails [https://github.com/rails/propshaft]
gem "propshaft"

# Use postgresql as the database for Active Record
gem "pg", "~> 1.5"

# Use the Puma web server [https://github.com/puma/puma]
gem "puma", ">= 6.0"

# Use JavaScript with ESM import maps [https://github.com/rails/importmap-rails]
gem "importmap-rails"

# Hotwire's SPA-like page accelerator [https://turbo.hotwired.dev]
gem "turbo-rails"

# Hotwire's modest JavaScript framework [https://stimulus.hotwired.dev]
gem "stimulus-rails"

# Use Tailwind CSS [https://github.com/rails/tailwindcss-rails]
gem "tailwindcss-rails"

# Build JSON APIs with ease [https://github.com/rails/jbuilder]
gem "jbuilder"

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[ windows jruby ]

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

# Authentication
gem "devise", "~> 4.9"

# Background jobs
gem "redis", "~> 5.0"
gem "sidekiq", "~> 8.1"

# Full-text search
gem "pg_search", "~> 2.3"

# Pagination
gem "kaminari", "~> 1.2"
gem "kaminari-tailwind"

# SEO-friendly slugs
gem "friendly_id", "~> 5.5"

# Product images
gem "image_processing", "~> 1.12"
gem "active_storage_validations"
gem "aws-sdk-s3", require: false

# Soft delete for discontinued products
gem "discard", "~> 1.3"

# SEO meta/OG tags
gem "meta-tags"

# Payments: EasyPaisa (EasyPay OpenAPI hosted checkout) — no official gem;
# integration built directly on Ruby's stdlib OpenSSL + Net::HTTP (see app/services/easypaisa_gateway.rb)

# Rate limiting / basic abuse protection on login, checkout, and webhook endpoints
gem "rack-attack"

# Error tracking in production (no-ops until SENTRY_DSN is set — see config/initializers/sentry.rb)
gem "sentry-ruby"
gem "sentry-rails"

group :development, :test do
  # See https://guides.rubyonrails.org/debugging_rails_applications.html#debugging-with-the-debug-gem
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"

  # Audits gems for known security defects (use config/bundler-audit.yml to ignore issues)
  gem "bundler-audit", require: false

  # Static analysis for security vulnerabilities [https://brakemanscanner.org/]
  gem "brakeman", require: false

  # Omakase Ruby styling [https://github.com/rails/rubocop-rails-omakase/]
  gem "rubocop-rails-omakase", require: false

  gem "rspec-rails"
  gem "factory_bot_rails"
  gem "faker"
  gem "dotenv-rails"
end

group :development do
  # Use console on exceptions pages [https://github.com/rails/web-console]
  gem "web-console"
  gem "annotate"
  gem "bullet"
  gem "letter_opener"
end

group :test do
  gem "shoulda-matchers"
  gem "capybara"
  gem "selenium-webdriver"
  gem "database_cleaner-active_record"
end

gem "csv", "~> 3.3"

gem "prawn", "~> 2.4"
gem "prawn-table", "~> 0.2.2"

gem "fiddle", "~> 1.1"
