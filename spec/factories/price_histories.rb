FactoryBot.define do
  factory :price_history do
    subscription { nil }
    price { "9.99" }
    recorded_on { "2025-08-13" }
  end
end
