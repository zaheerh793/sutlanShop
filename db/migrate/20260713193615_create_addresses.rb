class CreateAddresses < ActiveRecord::Migration[8.1]
  def change
    create_table :addresses do |t|
      t.references :user, null: true, foreign_key: true
      t.integer :address_type, null: false, default: 0
      t.string :full_name, null: false
      t.string :line1, null: false
      t.string :line2
      t.string :city, null: false
      t.string :state
      t.string :postal_code, null: false
      t.string :country, null: false, default: "PK"
      t.string :phone, null: false
      t.boolean :default, null: false, default: false

      t.timestamps
    end
  end
end
