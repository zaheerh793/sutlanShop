FactoryBot.define do
  factory :product_variant do
    product
    size { :queen }
    color { "White" }
    color_hex { "#FFFFFF" }
    sequence(:sku) { |n| "SKU-#{n}-VAR" }
    price_override { nil }
    stock_quantity { 10 }
    active { true }
  end
end
