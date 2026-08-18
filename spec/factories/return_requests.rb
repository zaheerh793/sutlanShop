FactoryBot.define do
  factory :return_request do
    association :order
    reason { "Wrong size arrived" }
    resolution_type { :refund }
    status { :pending }
  end
end
