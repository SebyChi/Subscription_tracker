class RemoveBaseCostFromMonthlyExpense < ActiveRecord::Migration[8.0]
  def change
    remove_column :monthly_expenses, :base_cost, :decimal
  end
end
