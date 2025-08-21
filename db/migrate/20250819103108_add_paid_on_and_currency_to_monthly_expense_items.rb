class AddPaidOnAndCurrencyToMonthlyExpenseItems < ActiveRecord::Migration[8.0]
  def change
    add_column :monthly_expense_items, :paid_on, :date
    add_column :monthly_expense_items, :currency, :string
  end
end
