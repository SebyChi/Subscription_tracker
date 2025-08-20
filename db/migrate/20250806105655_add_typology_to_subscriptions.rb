class AddTypologyToSubscriptions < ActiveRecord::Migration[8.0]
  def change
    add_column :subscriptions, :typology, :string
  end
end
