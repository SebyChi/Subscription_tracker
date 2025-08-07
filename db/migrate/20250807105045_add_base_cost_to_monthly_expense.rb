class AddBaseCostToMonthlyExpense < ActiveRecord::Migration[8.0]
  def change
    add_column :monthly_expenses, :base_cost, :decimal
  end
end
