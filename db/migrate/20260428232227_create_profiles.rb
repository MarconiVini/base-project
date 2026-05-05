class CreateProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :profiles do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name
      t.integer :role, default: 1  # user=1, admin=255

      t.timestamps
    end
  end
end
