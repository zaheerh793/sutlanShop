FactoryBot.define do
  factory :order do
    user { nil }
    guest_email { "shopper@example.com" }
    status { :pending }
    payment_status { :awaiting_payment }
    subtotal { 79.00 }
    shipping_amount { 0 }
    tax_amount { 0 }
    discount_amount { 0 }
    total_amount { 79.00 }
    association :shipping_address, factory: :address
    association :billing_address, factory: :address
  end
end
