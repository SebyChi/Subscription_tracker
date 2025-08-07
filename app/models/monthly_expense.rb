class MonthlyExpense < ApplicationRecord
  validates :month, :total_paid, presence: true

  has_paper_trail

  after_initialize do
    self.total_paid ||= 0
  end

  def self.new_month
    if Date.today.day == 1
      current_month_year = Date.today.strftime("%B %Y")
      MonthlyExpense.create!(month: current_month_year, total_paid: 0)
    end
  end

  def self.update_price(subscription)
    current_month = Date.today.strftime("%B %Y")
    expense = MonthlyExpense.find_by(month: current_month)
    expense&.total_paid += subscription.base_cost
    expense&.save!
  end
end
