class AddBaseCostToItems < ActiveRecord::Migration[8.0]
  def change
    add_column :items, :base_cost, :decimal, precision: 10, scale: 2
  end
end
