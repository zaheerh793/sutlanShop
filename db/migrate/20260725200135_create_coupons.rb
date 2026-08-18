class CreateCoupons < ActiveRecord::Migration[8.1]
  def change
    create_table :coupons do |t|
      t.string :code, null: false
      t.integer :discount_type, null: false, default: 0
      t.decimal :value, precision: 10, scale: 2, null: false
      t.boolean :active, null: false, default: true
      t.datetime :expires_at
      t.decimal :minimum_subtotal, precision: 10, scale: 2
      t.integer :usage_limit
      t.integer :times_used, null: false, default: 0

      t.timestamps
    end
    add_index :coupons, :code, unique: true
  end
end
