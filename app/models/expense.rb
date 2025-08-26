class Expense < ApplicationRecord
  validates :cost, :name, :currency, :paid_on, :category, presence: true
  belongs_to :monthly_expense

  has_paper_trail
end
