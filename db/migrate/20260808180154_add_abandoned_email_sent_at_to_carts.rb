class AddAbandonedEmailSentAtToCarts < ActiveRecord::Migration[8.1]
  def change
    add_column :carts, :abandoned_email_sent_at, :datetime
  end
end
