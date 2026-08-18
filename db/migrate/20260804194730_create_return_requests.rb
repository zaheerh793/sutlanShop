class CreateReturnRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :return_requests do |t|
      t.references :order, null: false, foreign_key: true, index: { unique: true }
      t.text :reason, null: false
      t.integer :resolution_type, null: false, default: 0
      t.integer :status, null: false, default: 0

      t.timestamps
    end
  end
end
