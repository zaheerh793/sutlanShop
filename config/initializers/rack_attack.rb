class Rack::Attack
  Rack::Attack.cache.store = ActiveSupport::Cache::RedisCacheStore.new(url: ENV.fetch("REDIS_URL", "redis://localhost:6379/1"))

  throttle("logins/ip", limit: 10, period: 60) do |req|
    req.ip if req.path == "/users/sign_in" && req.post?
  end

  throttle("checkout/ip", limit: 20, period: 60) do |req|
    req.ip if req.path == "/checkout" && req.post?
  end

  throttle("easypaisa_webhook/ip", limit: 60, period: 60) do |req|
    req.ip if req.path == "/webhooks/easypaisa"
  end

  throttle("jazzcash_webhook/ip", limit: 60, period: 60) do |req|
    req.ip if req.path == "/webhooks/jazzcash"
  end

  throttle("newsletter/ip", limit: 5, period: 60) do |req|
    req.ip if req.path == "/subscribers" && req.post?
  end

  throttle("coupon/ip", limit: 20, period: 60) do |req|
    req.ip if req.path == "/coupon" && req.post?
  end

  throttle("order_lookup/ip", limit: 10, period: 60) do |req|
    req.ip if req.path == "/track-order" && req.post?
  end
end
