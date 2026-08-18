FactoryBot.define do
  factory :cart do
    user { nil }
    sequence(:session_id) { |n| "guest-session-#{n}" }
  end
end
