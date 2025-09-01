class MonthlyExpense < ApplicationRecord
  validates :month_name, :total_paid, presence: true
  has_many :expenses, dependent: :destroy

  has_paper_trail

  after_initialize do
    self.total_paid ||= 0
  end

  def self.new_month
    return unless Date.today.day == 1
      current_month_year = Date.today.strftime("%B %Y")
      MonthlyExpense.create!(month_name: current_month_year, total_paid: 0)
      MonthlyExpense.add_yearly_subs
  end

  def self.add_yearly_subs
    Subscription.where("plan_type = ? AND status = ?", "yearly", true).find_each do |sub|
      expense = MonthlyExpense.find_by(month_name: Date.today.strftime("%B %Y"))
      expense&.total_paid += sub.base_cost
      expense.save
      expense&.add_subscription(sub)
    end
  end

  def self.update_price(subscription)
    return unless subscription.status
      current_month = Date.today.strftime("%B %Y")
      expense = MonthlyExpense.find_by(month_name: current_month)
      return if expense&.expenses&.exists?(name: subscription.name)
      expense&.total_paid += subscription.base_cost || 0
      expense&.save!
      expense&.add_subscription(subscription)
  end

  def add_subscription(subscription)
    self.expenses.create!(
      name: subscription.name,
      cost: subscription.base_cost,
      currency: subscription.currency,
      paid_on: Date.today,
      category: subscription.category
    )
  end
end
