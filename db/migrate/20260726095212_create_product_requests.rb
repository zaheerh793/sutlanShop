class CreateProductRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :product_requests do |t|
      t.string :product_name, null: false
      t.text :details
      t.string :email, null: false
      t.integer :status, null: false, default: 0

      t.timestamps
    end
  end
end
