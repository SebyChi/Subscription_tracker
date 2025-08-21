class AddDefaultSubscriptions < ActiveRecord::Migration[8.0]
  def up
    Subscription.create!(name: "Digital Ocean", cost: 16.66, expires_on: Date.today, plan_type: "monthly", currency: "usd", category: "dev_&_design", typology: "variable")
    Subscription.create!(name: "Digital Ocean 2", cost: 70, expires_on: Date.today, plan_type: "monthly", currency: "usd", category: "dev_&_design", typology: "variable")
    Subscription.create!(name: "Google Cloud zRK734", cost: 1390.12, expires_on: Date.today, plan_type: "monthly", currency: "usd", category: "dev_&_design", typology: "variable")
    Subscription.create!(name: "Google GSuite Eventya", cost: 333, expires_on: Date.today, plan_type: "monthly", currency: "eur", category: "dev_&_design", typology: "variable")
    Subscription.create!(name: "ELEVENLABS.IO", cost: 22, expires_on: Date.today, plan_type: "monthly", currency: "usd", category: "dev_&_design", typology: "fixed")
    Subscription.create!(name: "Github INC", cost: 50, expires_on: Date.today, plan_type: "monthly", currency: "usd", category: "dev_&_design", typology: "fixed")
    Subscription.create!(name: "Twilio", cost: 32.55, expires_on: Date.today, plan_type: "monthly", currency: "usd", category: "dev_&_design", typology: "fixed")
    Subscription.create!(name: "Adobe Iulia Florea", cost: 65, expires_on: Date.today, plan_type: "monthly", currency: "eur", category: "dev_&_design", typology: "fixed")
    Subscription.create!(name: "Adobe Cosmin Nica", cost: 29.99, expires_on: Date.today, plan_type: "monthly", currency: "eur", category: "dev_&_design", typology: "fixed")
    Subscription.create!(name: "Adobe Paul Opricean", cost: 51.96, expires_on: Date.today, plan_type: "monthly", currency: "eur", category: "dev_&_design", typology: "fixed")
    Subscription.create!(name: "Mobbin", cost: 35.98, expires_on: Date.today, plan_type: "monthly", currency: "usd", category: "dev_&_design", typology: "fixed")
    Subscription.create!(name: "FIGMA", cost: 45, expires_on: Date.today, plan_type: "monthly", currency: "eur", category: "dev_&_design", typology: "fixed")
    Subscription.create!(name: "1Password", cost: 160.47, expires_on: Date.today, plan_type: "monthly", currency: "eur", category: "dev_&_design", typology: "fixed")
    Subscription.create!(name: "Bugsnag", cost: 39, expires_on: Date.today, plan_type: "monthly", currency: "usd", category: "dev_&_design", typology: "fixed")
    Subscription.create!(name: "MattterPort", cost: 20.33, expires_on: Date.today, plan_type: "monthly", currency: "eur", category: "dev_&_design", typology: "fixed")
    Subscription.create!(name: "AWS EMEA", cost: 12.8, expires_on: Date.today, plan_type: "monthly", currency: "eur", category: "dev_&_design", typology: "fixed")
    Subscription.create!(name: "OPENAI Andrei", cost: 20, expires_on: Date.today, plan_type: "monthly", currency: "usd", category: "productivity", typology: "fixed")
    Subscription.create!(name: "OPENAI Ionut", cost: 20, expires_on: Date.today, plan_type: "monthly", currency: "usd", category: "productivity", typology: "fixed")
    Subscription.create!(name: "Basecamp", cost: 169, expires_on: Date.today, plan_type: "monthly", currency: "usd", category: "productivity", typology: "fixed")
    Subscription.create!(name: "Canva", cost: 12.43, expires_on: Date.today, plan_type: "monthly", currency: "eur", category: "marketing", typology: "fixed")
    Subscription.create!(name: "Intuit Mailchimp", cost: 53.24, expires_on: Date.today, plan_type: "monthly", currency: "eur", category: "marketing", typology: "fixed")
    Subscription.create!(name: "Microsoft", cost: 12.25, expires_on: Date.today, plan_type: "monthly", currency: "eur", category: "marketing", typology: "fixed")
    Subscription.create!(name: "Digi", cost: 88, expires_on: Date.today, plan_type: "monthly", currency: "eur", category: "others", typology: "fixed")
    Subscription.create!(name: "Vodafone", cost: 26, expires_on: Date.today, plan_type: "monthly", currency: "eur", category: "others", typology: "fixed")
    Subscription.create!(name: "NISRE-Apa", cost: 60, expires_on: Date.today, plan_type: "monthly", currency: "eur", category: "others", typology: "fixed")
    Subscription.create!(name: "Viniete masini", cost: 0.625, expires_on: Date.today, plan_type: "monthly", currency: "eur", category: "others", typology: "fixed")
    Subscription.create!(name: "Google GSuite Predeal", cost: 13.8, expires_on: Date.today, plan_type: "monthly", currency: "eur", category: "others_clients", typology: "fixed")
  end

  def down
    Subscription.where(name: [
      "Digital Ocean", "Digital Ocean 2", "Google Cloud zRK734", "Google GSuite Eventya",
      "ELEVENLABS.IO", "Github INC", "Twilio", "Adobe Iulia Florea", "Adobe Cosmin Nica",
      "Adobe Paul Opricean", "Mobbin", "FIGMA", "1Password", "Bugsnag", "MattterPort",
      "AWS EMEA", "OPENAI Andrei", "OPENAI Ionut", "Basecamp", "Canva", "Intuit Mailchimp",
      "Microsoft", "Digi", "Vodafone", "NISRE-Apa", "Viniete masini", "Google GSuite Predeal"
    ]).destroy_all
  end
end
