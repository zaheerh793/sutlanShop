class CreateProductVariants < ActiveRecord::Migration[8.1]
  def change
    create_table :product_variants do |t|
      t.references :product, null: false, foreign_key: true
      t.integer :size
      t.string :color, null: false
      t.string :color_hex
      t.string :sku, null: false
      t.decimal :price_override, precision: 10, scale: 2
      t.integer :stock_quantity, null: false, default: 0
      t.boolean :active, null: false, default: true

      t.timestamps
    end
    add_index :product_variants, :sku, unique: true
  end
end
