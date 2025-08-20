class MonthlyExpense < ApplicationRecord
  validates :month_name, :total_paid, presence: true
  has_many :expenses, dependent: :destroy

  has_paper_trail

  after_initialize do
    self.total_paid ||= 0
  end

  def self.new_month
    if Date.today.day == 1
      current_month_year = Date.today.strftime("%B %Y")
      MonthlyExpense.create!(month_name: current_month_year, total_paid: 0)
    end
    Subscription.where("plan_type = ?", "yearly").find_each do |sub|
      expense = MonthlyExpense.last
      expense.total_paid += CurrencyConverter.convert(sub.base_cost, sub.currency, "RON")
      expense.save!
    end
  end

  def self.update_price(subscription)
    current_month = Date.today.strftime("%B %Y")
    expense = MonthlyExpense.find_by(month_name: current_month)
<<<<<<< Updated upstream
    expense&.total_paid += subscription.base_cost
=======
    converted_cost = CurrencyConverter.convert(subscription.base_cost, subscription.currency, "RON")
    expense&.total_paid += converted_cost
>>>>>>> Stashed changes
    expense&.save!
    expense.add_subscription(subscription)
  end

  def add_subscription(subscription)
    self.expenses.create!(
      name: subscription.name,
      cost: subscription.base_cost,
      currency: subscription.currency,
      paid_on: Date.today
    )
  end
end
