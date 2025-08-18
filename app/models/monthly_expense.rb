class MonthlyExpense < ApplicationRecord
  validates :month_name, :total_paid, presence: true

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
  # Debugging
  puts "Found expense for current month: #{expense.inspect}"
  puts "Initial total_paid: #{expense.total_paid.inspect}"
    converted_cost = CurrencyConverter.convert(subscription.base_cost, subscription.currency, "RON")
    expense&.total_paid += converted_cost
      puts "Updated total_paid: #{expense.total_paid.inspect}"
    expense&.save!
  end
end
