class AddCategoryToSubscription < ActiveRecord::Migration[8.0]
  def change
    add_column :subscriptions, :category, :string
  end
end
