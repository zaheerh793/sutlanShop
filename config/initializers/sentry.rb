# Error tracking. No-ops entirely in development/test, and in production until
# SENTRY_DSN is set (sign up at sentry.io, create a Rails project, paste the
# DSN in as an environment variable — no code change needed).
if ENV["SENTRY_DSN"].present?
  Sentry.init do |config|
    config.dsn = ENV["SENTRY_DSN"]
    config.breadcrumbs_logger = [:active_support_logger, :http_logger]
    config.traces_sample_rate = 0.2
    config.environment = Rails.env
  end
end
