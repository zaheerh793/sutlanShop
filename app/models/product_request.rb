class ProductRequest < ApplicationRecord
  enum :status, { pending: 0, reviewed: 1, fulfilled: 2, declined: 3 }

  before_validation { self.email = email.to_s.strip.downcase }

  validates :product_name, presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
end
