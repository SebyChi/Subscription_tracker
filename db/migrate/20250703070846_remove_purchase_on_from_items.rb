class RemovePurchaseOnFromItems < ActiveRecord::Migration[8.0]
  def change
    remove_column :items, :purchase_on, :date
  end
end
