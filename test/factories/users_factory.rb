FactoryBot.define do
  factory :user do
    sequence(:email_address) { |n| "user#{n}@example.com" }
    user_name { "TestUser" }
    password { "securepassword" }
    password_confirmation { "securepassword" }
    preferred_currency { "RON" }
    role { "staff" }

    trait :admin do
      role { "admin" }
    end

    trait :usd_currency do
      preferred_currency { "USD" }
    end
  end
end
