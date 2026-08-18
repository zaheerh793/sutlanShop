class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :user, null: true, foreign_key: true
      t.string :order_number, null: false
      t.integer :status, null: false, default: 0
      t.integer :payment_status, null: false, default: 0
      t.string :guest_email
      t.decimal :subtotal, precision: 10, scale: 2, null: false, default: 0
      t.decimal :shipping_amount, precision: 10, scale: 2, null: false, default: 0
      t.decimal :tax_amount, precision: 10, scale: 2, null: false, default: 0
      t.decimal :discount_amount, precision: 10, scale: 2, null: false, default: 0
      t.decimal :total_amount, precision: 10, scale: 2, null: false, default: 0
      t.references :shipping_address, null: false, foreign_key: { to_table: :addresses }
      t.references :billing_address, null: true, foreign_key: { to_table: :addresses }
      t.string :easypaisa_transaction_id
      t.string :coupon_code
      t.string :tracking_number
      t.string :shipping_carrier
      t.datetime :placed_at
      t.datetime :paid_at
      t.datetime :shipped_at
      t.datetime :delivered_at
      t.datetime :cancelled_at

      t.timestamps
    end
    add_index :orders, :order_number, unique: true
  end
end
