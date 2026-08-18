FactoryBot.define do
  factory :product_request do
    product_name { "Linen duvet cover in Charcoal" }
    details { "Queen size, if possible." }
    sequence(:email) { |n| "shopper#{n}@example.com" }
    status { :pending }
  end
end
