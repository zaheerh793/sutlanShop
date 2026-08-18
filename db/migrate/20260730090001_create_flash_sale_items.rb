class CreateFlashSaleItems < ActiveRecord::Migration[8.1]
  def change
    create_table :flash_sale_items do |t|
      t.references :flash_sale, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.decimal :flash_price, precision: 10, scale: 2, null: false

      t.timestamps
    end

    add_index :flash_sale_items, [:flash_sale_id, :product_id], unique: true
  end
end
