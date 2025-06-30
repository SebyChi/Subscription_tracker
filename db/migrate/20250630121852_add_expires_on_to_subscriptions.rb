class AddExpiresOnToSubscriptions < ActiveRecord::Migration[8.0]
  def change
    add_column :subscriptions, :expires_on, :date
  end
end
