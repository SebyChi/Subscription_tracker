FactoryBot.define do
  factory :subscription do
    name { "Netflix" }
    cost { 30 }
    base_cost { 99.99 }
    expires_on { Date.today + 30 }
    plan_type { "monthly" }
    category { "entertainment" }
    currency { "EUR" }
    typology { "Fixed" }
    status { true }
    skip_conversion { false }
  end
end
