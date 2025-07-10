class AddBaseCostToSubscription < ActiveRecord::Migration[8.0]
  def change
    add_column :subscriptions, :base_cost, :float
  end
end
