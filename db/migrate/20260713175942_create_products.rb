class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.string :title, null: false
      t.string :slug, null: false
      t.text :description
      t.text :short_description
      t.references :category, null: false, foreign_key: true
      t.string :sku, null: false
      t.decimal :base_price, precision: 10, scale: 2, null: false
      t.decimal :sale_price, precision: 10, scale: 2
      t.string :material
      t.integer :thread_count
      t.integer :product_type, null: false, default: 0
      t.integer :status, null: false, default: 0
      t.boolean :featured, null: false, default: false
      t.decimal :avg_rating, precision: 3, scale: 2, null: false, default: 0
      t.integer :reviews_count, null: false, default: 0
      t.string :meta_title
      t.text :meta_description
      t.datetime :discarded_at

      t.timestamps
    end
    add_index :products, :slug, unique: true
    add_index :products, :sku, unique: true
    add_index :products, :discarded_at
    add_index :products, :status
    add_index :products, :featured
  end
end
