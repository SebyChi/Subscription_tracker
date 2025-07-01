class CreateItems < ActiveRecord::Migration[8.0]
  def change
    create_table :items do |t|
      t.string :name
      t.integer :amount
      t.integer :value

      t.timestamps
    end
  end
end
