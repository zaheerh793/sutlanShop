FactoryBot.define do
  factory :coupon do
    sequence(:code) { |n| "SAVE#{n}" }
    discount_type { :percentage }
    value { 10 }
    active { true }
    expires_at { nil }
    minimum_subtotal { nil }
    usage_limit { nil }
    times_used { 0 }
  end
end
