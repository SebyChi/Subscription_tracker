class RenamePurchaseOnToPurchasedOnInItems < ActiveRecord::Migration[8.0]
  def change
    rename_column :items, :purchase_on, :purchased_on
  end
end
