class AddUserObservationToPriceHistories < ActiveRecord::Migration[8.0]
  def change
    add_column :price_histories, :user_observation, :text
  end
end
