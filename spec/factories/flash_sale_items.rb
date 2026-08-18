FactoryBot.define do
  factory :flash_sale_item do
    flash_sale
    product
    flash_price { 49.00 }
  end
end
