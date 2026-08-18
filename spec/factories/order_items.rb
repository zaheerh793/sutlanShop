FactoryBot.define do
  factory :order_item do
    order
    product
    product_variant
    product_title { "Egyptian Cotton Sheet Set" }
    variant_description { "Queen / White" }
    sku { "SKU-ITEM" }
    unit_price { 79.00 }
    quantity { 1 }
    total { 79.00 }
  end
end
