class AddLanguageAndTimezoneToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :preferred_language, :string
    add_column :users, :preferred_timezone, :string
  end
end
