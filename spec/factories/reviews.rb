FactoryBot.define do
  factory :review do
    product
    user
    order_item { nil }
    rating { 5 }
    title { "Lovely sheets" }
    comment { "Soft and breathable, exactly as described." }
    verified_purchase { false }
    approved { true }
  end
end
