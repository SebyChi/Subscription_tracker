class CreateMonthlyExpenseItems < ActiveRecord::Migration[8.0]
  def change
    create_table :monthly_expense_items do |t|
      t.references :monthly_expense, null: false, foreign_key: true
      t.decimal :cost
      t.string :name

      t.timestamps
    end
  end
end
