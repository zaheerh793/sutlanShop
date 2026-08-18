class CreateReviews < ActiveRecord::Migration[8.1]
  def change
    create_table :reviews do |t|
      t.references :product, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.references :order_item, null: true, foreign_key: { on_delete: :nullify }
      t.integer :rating, null: false
      t.string :title
      t.text :comment
      t.boolean :verified_purchase, null: false, default: false
      t.boolean :approved, null: false, default: true

      t.timestamps
    end
    add_index :reviews, [:user_id, :product_id], unique: true
  end
end
