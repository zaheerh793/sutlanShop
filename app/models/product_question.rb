class ProductQuestion < ApplicationRecord
  belongs_to :product
  belongs_to :user, optional: true

  validates :question, presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }, unless: :user_id

  scope :answered, -> { where.not(answer: [nil, ""]) }
  scope :unanswered, -> { where(answer: [nil, ""]) }

  before_validation { self.email = email.to_s.strip.downcase if email.present? }

  def asker_email
    user&.email || email
  end

  def answer!(text)
    update!(answer: text, answered_at: Time.current)
    ProductQuestionMailer.answered(self).deliver_later
  end
end
