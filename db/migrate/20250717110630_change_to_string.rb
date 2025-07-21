class ChangeToString < ActiveRecord::Migration[8.0]
  def change
    change_column :items, :serial_number, :string
  end
end
