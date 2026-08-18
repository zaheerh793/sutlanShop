class Coupon < ApplicationRecord
  enum :discount_type, { percentage: 0, fixed_amount: 1 }

  before_validation { self.code = code.to_s.strip.upcase }

  validates :code, presence: true, uniqueness: true
  validates :value, numericality: { greater_than: 0 }
  validates :value, numericality: { less_than_or_equal_to: 100 }, if: :percentage?

  scope :active, -> { where(active: true) }

  def usable?(subtotal:)
    return false unless active?
    return false if expires_at.present? && expires_at.past?
    return false if minimum_subtotal.present? && subtotal < minimum_subtotal
    return false if usage_limit.present? && times_used >= usage_limit

    true
  end

  def discount_for(subtotal)
    raw = percentage? ? subtotal * value / 100.0 : value
    [raw, subtotal].min.round(2)
  end
end
