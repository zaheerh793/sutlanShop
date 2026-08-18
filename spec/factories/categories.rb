FactoryBot.define do
  factory :category do
    sequence(:name) { |n| "Category #{n}" }
    description { "A cozy category of home textiles." }
    position { 0 }
    active { true }
    parent { nil }
  end
end
