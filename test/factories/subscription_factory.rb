FactoryBot.define do
  factory :subscription do
    name { "Netflix" }
    cost { 30 }
    expires_on { Date.today + 30 }
    plan_type { "monthly" }
    category { "furniture" }
    currency { "EUR" }
  end
end
