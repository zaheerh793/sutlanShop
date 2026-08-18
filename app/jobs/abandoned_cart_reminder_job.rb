# Self-scheduling — no cron gem in this app, so each cart_item change schedules
# its own delayed check rather than a recurring job scanning all carts. Since
# CartItem#cart is `touch: true`, adding another item before this fires bumps
# cart.updated_at, so the staleness check below naturally lets only the most
# recent scheduled check actually send anything — no need to track/cancel
# earlier-scheduled jobs.
#
# Guest carts have no email until checkout, so this only ever reaches
# logged-in users' carts (see Cart#user_id check below).
class AbandonedCartReminderJob < ApplicationJob
  queue_as :default

  ABANDONED_AFTER = 2.hours

  def perform(cart_id, scheduled_for_updated_at)
    cart = Cart.find_by(id: cart_id)
    return unless cart
    return if cart.user_id.blank?
    return if cart.abandoned_email_sent_at.present?
    return if cart.cart_items.none?
    return unless cart.updated_at.to_i == scheduled_for_updated_at.to_i

    CartMailer.abandoned(cart).deliver_later
    cart.update_column(:abandoned_email_sent_at, Time.current)
  end
end
