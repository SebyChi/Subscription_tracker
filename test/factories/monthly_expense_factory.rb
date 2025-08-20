FactoryBot.define do
  factory :monthly_expense do
    month_name { Date.today.strftime("%B %Y") }
    total_paid { 2000 }
  end
end
