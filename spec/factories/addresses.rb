FactoryBot.define do
  factory :address do
    user { nil }
    address_type { :shipping }
    full_name { "Jane Doe" }
    line1 { "123 Main St" }
    city { "Lahore" }
    state { "Punjab" }
    postal_code { "54000" }
    country { "PK" }
    phone { "03001234567" }
    default { false }
  end
end
