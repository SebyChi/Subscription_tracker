FactoryBot.define do
  factory :monthly_expense_item do
    monthly_expense { nil }
    cost { "9.99" }
    name { "MyString" }
  end
end
