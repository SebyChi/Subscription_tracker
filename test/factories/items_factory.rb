FactoryBot.define do
  factory :item do
    name { "Masa" }
    value { 50 }
    serial_number { "1234" }
    category { "furniture" }
    purchased_on { Date.today }
  end
end
