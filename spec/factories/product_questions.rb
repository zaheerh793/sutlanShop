FactoryBot.define do
  factory :product_question do
    association :product
    email { "shopper@example.com" }
    question { "Does this run true to size?" }
  end
end
