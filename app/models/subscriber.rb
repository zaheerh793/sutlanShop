class Subscriber < ApplicationRecord
  before_validation { self.email = email.to_s.strip.downcase }

  validates :email, presence: true, uniqueness: true,
    format: { with: URI::MailTo::EMAIL_REGEXP }

  scope :active, -> { where(unsubscribed_at: nil) }
end
