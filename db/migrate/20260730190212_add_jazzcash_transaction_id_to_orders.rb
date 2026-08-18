class AddJazzcashTransactionIdToOrders < ActiveRecord::Migration[8.1]
  def change
    add_column :orders, :jazzcash_transaction_id, :string
  end
end
