class CartItem < ApplicationRecord
  belongs_to :cart, touch: true
  belongs_to :product_variant

  validates :quantity, numericality: { greater_than: 0 }
  validates :product_variant_id, uniqueness: { scope: :cart_id }

  delegate :product, to: :product_variant

  after_commit :schedule_abandoned_cart_reminder, on: [:create, :update]

  def line_total
    unit_price * quantity
  end

  private

  # Guest carts have no email captured yet — nothing to send to until checkout.
  def schedule_abandoned_cart_reminder
    return if cart.user_id.blank?

    AbandonedCartReminderJob.set(wait: AbandonedCartReminderJob::ABANDONED_AFTER)
      .perform_later(cart.id, cart.updated_at)
  end
end
