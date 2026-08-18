class ReturnRequest < ApplicationRecord
  belongs_to :order

  enum :resolution_type, { refund: 0, exchange: 1 }
  enum :status, { pending: 0, approved: 1, rejected: 2, completed: 3 }

  validates :reason, presence: true
  validates :order_id, uniqueness: true

  def approve!
    update!(status: :approved)
    OrderMailer.return_request_updated(self).deliver_later
  end

  def reject!
    update!(status: :rejected)
    OrderMailer.return_request_updated(self).deliver_later
  end

  def complete!
    update!(status: :completed)
    OrderMailer.return_request_updated(self).deliver_later
  end
end
