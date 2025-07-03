class AddPurchasedOnToItem < ActiveRecord::Migration[8.0]
  def change
    add_column :items, :purchased_on, :date
  end
end
