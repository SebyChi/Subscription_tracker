class BackfillJune2025Subscriptions < ActiveRecord::Migration[8.0]
  def up
    month = MonthlyExpense.find_or_create_by!(month_name: "June 2025")

    subscriptions.each do |sub_data|
      sub = Subscription.new(
        name: sub_data[:name],
        cost: sub_data[:cost],
        currency: sub_data[:currency],
        plan_type: "monthly",
        category: sub_data[:category]
      )

      sub.convert_monthly

      month.expenses.create!(
        name: sub.name,
        cost: sub.base_cost,
        currency: "RON",
        category: sub.category,
        paid_on: Date.new(2025, 6, 1)
      )

      month.total_paid += sub.base_cost
    end

    month.save!
  end

  def down
    month = MonthlyExpense.find_by(month_name: "June 2025")
    return unless month

    names = subscriptions.map { |sub| sub[:name] }

    month.expenses.where(name: names).destroy_all
    month.update!(total_paid: 0)
  end

  private

  def subscriptions
    [
      { name: "Digital Ocean", cost: 16.66, currency: "usd", category: "dev_&_design" },
      { name: "Digital Ocean 2", cost: 70, currency: "usd", category: "dev_&_design" },
      { name: "Google Cloud zRK734", cost: 1390.12, currency: "usd", category: "dev_&_design" },
      { name: "Google GSuite Eventya", cost: 333, currency: "eur", category: "dev_&_design" },
      { name: "ELEVENLABS.IO", cost: 22, currency: "usd", category: "dev_&_design" },
      { name: "Github INC", cost: 50, currency: "usd", category: "dev_&_design" },
      { name: "Twilio", cost: 32.55, currency: "usd", category: "dev_&_design" },
      { name: "Adobe", cost: 146.95, currency: "eur", category: "dev_&_design" },
      { name: "Mobbin", cost: 35.98, currency: "usd", category: "dev_&_design" },
      { name: "FIGMA", cost: 45, currency: "eur", category: "dev_&_design" },
      { name: "1Password", cost: 160.47, currency: "eur", category: "dev_&_design" },
      { name: "Bugsnag", cost: 39, currency: "usd", category: "dev_&_design" },
      { name: "MattterPort", cost: 20.33, currency: "eur", category: "dev_&_design" },
      { name: "AWS EMEA", cost: 12.8, currency: "eur", category: "dev_&_design" },
      { name: "OPENAI Andrei", cost: 20, currency: "usd", category: "productivity" },
      { name: "OPENAI Ionut", cost: 20, currency: "usd", category: "productivity" },
      { name: "Basecamp", cost: 169, currency: "usd", category: "productivity" },
      { name: "Canva", cost: 12.43, currency: "eur", category: "marketing" },
      { name: "Intuit Mailchimp", cost: 53.24, currency: "eur", category: "marketing" },
      { name: "Microsoft", cost: 12.25, currency: "eur", category: "marketing" },
      { name: "Digi", cost: 88, currency: "eur", category: "others" },
      { name: "Vodafone", cost: 26, currency: "eur", category: "others" },
      { name: "NISRE-Apa", cost: 60, currency: "eur", category: "others" },
      { name: "Viniete masini", cost: 0.625, currency: "eur", category: "others" },
      { name: "Google GSuite Predeal", cost: 13.8, currency: "eur", category: "others_clients" }
    ]
  end
end
