class RenameMonthToMonthName < ActiveRecord::Migration[8.0]
  def change
    rename_column :monthly_expenses, :month, :month_name
  end
end
