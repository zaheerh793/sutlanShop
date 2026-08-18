class StockAlert < ApplicationRecord
  belongs_to :product_variant

  before_validation { self.email = email.to_s.strip.downcase }

  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :email, uniqueness: { scope: :product_variant_id }

  scope :pending, -> { where(notified_at: nil) }
end
