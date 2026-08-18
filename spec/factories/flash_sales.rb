FactoryBot.define do
  factory :flash_sale do
    sequence(:name) { |n| "Flash Sale #{n}" }
    starts_at { 1.hour.ago }
    ends_at { 1.day.from_now }
    active { true }
  end
end
