class CreateStockAlerts < ActiveRecord::Migration[8.1]
  def change
    create_table :stock_alerts do |t|
      t.references :product_variant, null: false, foreign_key: true
      t.string :email, null: false
      t.datetime :notified_at

      t.timestamps
    end
    add_index :stock_alerts, [:product_variant_id, :email], unique: true
  end
end
