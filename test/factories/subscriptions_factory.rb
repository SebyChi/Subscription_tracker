FactoryBot.define do
  factory :subscription do
    name { "Netflix" }
    cost { 30 }
    expires_on { Date.today + 30 }
    plan_type { "monthly" }
    category { "entertainment" }
    currency { "EUR" }
    typology { "Fixed" }
  end
end
