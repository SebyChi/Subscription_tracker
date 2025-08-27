class BackfillJuly2025Subscriptions < ActiveRecord::Migration[7.1]
  def up
    month = MonthlyExpense.find_or_create_by!(month_name: "July 2025")

    subscriptions.each do |sub_data|
      sub = Subscription.new(
        name: sub_data[:name],
        cost: sub_data[:cost],
        currency: sub_data[:currency],
        plan_type: "monthly",
        category: sub_data[:category],
        expires_on: sub_data[:expires_on]
      )

      sub.convert_monthly

      month.expenses.create!(
        name: sub.name,
        cost: sub.cost,
        currency: "RON",
        category: sub.category,
        paid_on: sub.expires_on
      )

      month.total_paid += sub.cost
    end
    month.save!
  end

  def down
    month = MonthlyExpense.find_by(month_name: "July 2025")
    return unless month

    names = subscriptions.map { |sub| sub[:name] }

    month.expenses.where(name: names).destroy_all
    month.update!(total_paid: 0)
  end

  private

  def subscriptions
    [
      { name: "Comision pe operatiune", cost: 30, currency: "ron", category: "others", expires_on: Date.new(2025, 7, 31) },
      { name: "Intuit Mailchimp", cost: 544.69, currency: "ron", category: "marketing", expires_on: Date.new(2025, 7, 31) },
      { name: "BUGSNAG", cost: 176.59, currency: "ron", category: "dev_&_design", expires_on: Date.new(2025, 7, 18) },
      { name: "1PASSWORD", cost: 787.06, currency: "ron", category: "dev_&_design", expires_on: Date.new(2025, 7, 16) },
      { name: "Microsoft G101941167", cost: 64.42, currency: "ron", category: "productivity", expires_on: Date.new(2025, 7, 13) },
      { name: "FIGMA", cost: 2255.89, currency: "ron", category: "dev_&_design", expires_on: Date.new(2025, 7, 12) },
      { name: "Link Mobility Poland", cost: 270.4, currency: "ron", category: "dev_&_design", expires_on: Date.new(2025, 7, 11) },
      { name: "Adobe", cost: 662.99, currency: "ron", category: "others", expires_on: Date.new(2025, 7, 9) },
      { name: "ELEVENLABS.IO", cost: 97.97, currency: "ron", category: "dev_&_design", expires_on: Date.new(2025, 7, 7) },
      { name: "TWILIO", cost: 193, currency: "ron", category: "dev_&_design", expires_on: Date.new(2025, 7, 5) },
      { name: "GSuite Predeal", cost: 72.28, currency: "ron", category: "others_clients", expires_on: Date.new(2025, 7, 3) },
      { name: "Digital Ocean", cost: 509.5, currency: "ron", category: "dev_&_design", expires_on: Date.new(2025, 7, 2) },
      { name: "FACEBK EAQRSUG2K2", cost: 199.71, currency: "ron", category: "marketing", expires_on: Date.new(2025, 7, 2) },
      { name: "OPENAI Chatgpt", cost: 90.12, currency: "ron", category: "productivity", expires_on: Date.new(2025, 7, 16) },
      { name: "Basecamp", cost: 754.8, currency: "ron", category: "productivity", expires_on: Date.new(2025, 7, 6) },
      { name: "Google Cloud cwq333", cost: 8228.84, currency: "ron", category: "productivity", expires_on: Date.new(2025, 7, 4) },
      { name: "GSuite Eventya", cost: 1743.17, currency: "ron", category: "productivity", expires_on: Date.new(2025, 7, 3) },
      { name: "AWS Emea", cost: 65.26, currency: "ron", category: "dev_&_design", expires_on: Date.new(2025, 7, 3) },
      { name: "Digital Ocean 2", cost: 74.73, curreny: "ron", category: "dev_&_design", expires_on: Date.new(2025, 7, 2) },
      { name: "HZONE", cost: 351.60, currency: "ron", category: "dev_&_design", expires_on: Date.new(2025, 7, 23) },
      { name: "CYBER FOLKS", cost: 120.38, currency: "ron", category: "dev_&_design", expires_on: Date.new(2025, 7, 27) }
    ]
  end
end
