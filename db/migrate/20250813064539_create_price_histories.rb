class CreatePriceHistories < ActiveRecord::Migration[8.0]
  def change
    create_table :price_histories do |t|
      t.references :subscription, null: false, foreign_key: true
      t.decimal :price
      t.date :recorded_on

      t.timestamps
    end
  end
end
