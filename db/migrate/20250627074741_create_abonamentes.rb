class CreateAbonamentes < ActiveRecord::Migration[8.0]
  def change
    create_table :abonamentes do |t|
      t.string :name
      t.float :cost

      t.timestamps
    end
  end
end
