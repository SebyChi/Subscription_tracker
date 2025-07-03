class AddPlanTypeToSubscription < ActiveRecord::Migration[8.0]
  def change
    add_column :subscriptions, :plan_type, :string
  end
end
