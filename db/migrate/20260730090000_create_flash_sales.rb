class CreateFlashSales < ActiveRecord::Migration[8.1]
  def change
    create_table :flash_sales do |t|
      t.string :name, null: false
      t.datetime :starts_at, null: false
      t.datetime :ends_at, null: false
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    add_index :flash_sales, [:active, :starts_at, :ends_at]
  end
end
