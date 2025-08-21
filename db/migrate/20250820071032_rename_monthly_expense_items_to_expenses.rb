class RenameMonthlyExpenseItemsToExpenses < ActiveRecord::Migration[8.0]
  def change
    rename_table :monthly_expense_items, :expenses
  end
end
