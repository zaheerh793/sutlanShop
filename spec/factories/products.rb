FactoryBot.define do
  factory :product do
    sequence(:title) { |n| "400 Thread Count Percale Sheet Set #{n}" }
    description { "Soft, breathable percale sheets for a great night's sleep." }
    short_description { "Premium percale sheet set." }
    category
    sequence(:sku) { |n| "SKU-#{n}" }
    base_price { 79.00 }
    sale_price { nil }
    material { "Percale" }
    thread_count { 400 }
    product_type { :sheet_set }
    status { :published }
    featured { false }
    discarded_at { nil }
  end
end
