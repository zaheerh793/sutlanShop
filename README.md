# Linen & Clay — Bedsheets Store

A B2C e-commerce storefront for bedding and home textiles, built with Rails 8.

## Stack

- Ruby 3.4.5, Rails 8.1
- PostgreSQL, Redis + Sidekiq (background jobs)
- Hotwire (Turbo + Stimulus), Tailwind CSS v4, Propshaft
- Devise (auth), pg_search (search), Kaminari (pagination), FriendlyId (slugs)
- Payments via **EasyPaisa** (EasyPay OpenAPI hosted checkout) — see `app/services/easypaisa_gateway.rb`
- RSpec + FactoryBot + Capybara for testing

## Setup

```bash
bundle install
bin/rails db:setup   # creates, migrates, and seeds the database
```

Copy `.env` and fill in:
- `EASYPAISA_STORE_ID` / `EASYPAISA_HASH_KEY` — from your EasyPaisa merchant sandbox/production account
- `AWS_*` — only needed if using S3 for Active Storage in production (`config/storage.yml`)

Start Redis locally (`redis-server`), then run the app:

```bash
bin/dev   # runs web (Puma) + Tailwind watcher + Sidekiq via Procfile.dev
```

Visit `http://localhost:3000`. Seeded admin login: `admin@example.com` / `password123`.

## Testing

```bash
bundle exec rspec
```

## Deployment

Docker-based (see `Dockerfile`), with `Procfile` defining `web` (Puma) and `worker` (Sidekiq) processes — no Kamal.
