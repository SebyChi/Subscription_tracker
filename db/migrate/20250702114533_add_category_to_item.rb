class AddCategoryToItem < ActiveRecord::Migration[8.0]
  def change
    add_column :items, :category, :string
  end
end
