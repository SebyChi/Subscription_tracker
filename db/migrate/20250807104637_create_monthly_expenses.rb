class CreateMonthlyExpenses < ActiveRecord::Migration[8.0]
  def change
    create_table :monthly_expenses do |t|
      t.decimal :total_paid
      t.string :month

      t.timestamps
    end
  end
end
