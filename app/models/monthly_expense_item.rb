class MonthlyExpenseItem < ApplicationRecord
  validates :cost, :name, :currency, :paid_on, presence: true
  belongs_to :monthly_expense

  has_paper_trail
end
