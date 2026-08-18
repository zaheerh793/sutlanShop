FactoryBot.define do
  factory :cart_item do
    cart
    product_variant
    quantity { 1 }
    unit_price { 79.00 }
  end
end
