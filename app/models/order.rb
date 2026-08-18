class Order < ApplicationRecord
  # Orders in these statuses have committed real inventory and count as real
  # sales — regardless of payment method, so Cash on Delivery orders (which
  # never reach payment_status: paid) are still counted as revenue.
  COMMITTED_STATUSES = %w[paid processing shipped delivered].freeze
  RETURN_WINDOW_DAYS = 30

  belongs_to :user, optional: true
  belongs_to :shipping_address, class_name: "Address"
  belongs_to :billing_address, class_name: "Address", optional: true
  has_many :order_items, dependent: :destroy
  has_one :return_request, dependent: :destroy

  enum :status, { pending: 0, paid: 1, processing: 2, shipped: 3, delivered: 4, cancelled: 5, refunded: 6 }
  enum :payment_status, { awaiting_payment: 0, paid: 1, failed: 2, refunded: 3 }, prefix: :payment
  enum :payment_method, { easypaisa: 0, cash_on_delivery: 1, jazzcash: 2 }

  scope :committed, -> { where(status: COMMITTED_STATUSES) }

  validates :order_number, presence: true, uniqueness: true
  validates :guest_email, presence: true, unless: :user_id

  before_validation :assign_order_number, on: :create

  def email_for_receipt
    user&.email || guest_email
  end

  # Customers can back out any time before the order ships — once it's
  # shipped/delivered/cancelled/refunded, only staff can adjust it further.
  def customer_cancellable?
    status.in?(%w[pending paid processing])
  end

  # Only orders actually received, and only within the return window, and only
  # once — a second request on the same order should go through support instead
  # of the self-serve form (see the return_request uniqueness validation).
  def return_requestable?
    delivered? && delivered_at.present? && delivered_at >= RETURN_WINDOW_DAYS.days.ago && return_request.blank?
  end

  # Guest order-lookup/return-request forms have no session-based ownership check,
  # so re-verifying the email the customer types against the order is the only
  # thing standing between a guest and someone else's order — never skip this.
  def email_matches?(email)
    email_for_receipt.to_s.casecmp(email.to_s.strip).zero?
  end

  # Idempotent — safe to call more than once from a retried webhook. Also
  # guards against a delayed webhook reviving an order the customer already
  # cancelled/got refunded in the meantime (see Order#cancel!/#refund!).
  def mark_paid!(transaction_id:)
    return if payment_paid? || cancelled? || refunded?

    transaction do
      update!(
        payment_status: :paid,
        status: :paid,
        paid_at: Time.current,
        **transaction_id_attributes(transaction_id)
      )
      decrement_stock!
      commit_coupon_usage!
    end

    OrderMailer.confirmation(self).deliver_later
  end

  def mark_payment_failed!
    return if payment_paid? || payment_failed?

    update!(payment_status: :failed)
    OrderMailer.payment_failed(self).deliver_later
  end

  def mark_processing!
    update!(status: :processing)
  end

  # Only emails the customer the first time an order transitions to shipped —
  # an admin correcting the tracking number afterward shouldn't resend it.
  def mark_shipped!(tracking_number: nil, shipping_carrier: nil)
    newly_shipped = !shipped?

    update!(
      status: :shipped,
      shipped_at: Time.current,
      tracking_number: tracking_number.presence || self.tracking_number,
      shipping_carrier: shipping_carrier.presence || self.shipping_carrier
    )

    OrderMailer.shipped(self).deliver_later if newly_shipped
  end

  # Cash on delivery collects payment at the door, so delivery is the moment
  # the order actually becomes paid — unlike EasyPaisa, there's no separate
  # webhook to flip payment_status, so this is the only place it happens.
  def mark_delivered!
    attrs = { status: :delivered, delivered_at: Time.current }
    attrs[:payment_status] = :paid if cash_on_delivery? && payment_awaiting_payment?
    update!(attrs)
  end

  # Restocks whatever this order had already committed from inventory —
  # a pending order that never paid/confirmed never touched stock, so there's
  # nothing to give back in that case.
  def cancel!
    return if cancelled? || refunded?

    transaction do
      if stock_committed?
        restock!
        release_coupon_usage!
      end
      update!(status: :cancelled, cancelled_at: Time.current)
    end
  end

  def refund!
    return if payment_refunded?

    transaction do
      if stock_committed?
        restock!
        release_coupon_usage!
      end
      update!(status: :refunded, payment_status: :refunded)
    end
  end

  # Cash on delivery has no online payment step, so the order is confirmed and
  # stock committed immediately — payment itself happens on delivery.
  def place_cash_on_delivery!
    transaction do
      update!(status: :processing)
      decrement_stock!
      commit_coupon_usage!
    end

    OrderMailer.confirmation(self).deliver_later
  end

  private

  def assign_order_number
    self.order_number ||= "ORD-#{SecureRandom.hex(6).upcase}"
  end

  # Each online gateway records its own transaction id column — dispatches on
  # the order's payment_method so mark_paid! stays gateway-agnostic.
  def transaction_id_attributes(transaction_id)
    case payment_method
    when "jazzcash" then { jazzcash_transaction_id: transaction_id }
    else { easypaisa_transaction_id: transaction_id }
    end
  end

  # Best-effort: never lets a stale/deleted variant block payment confirmation.
  # Locks each variant row (inside the caller's transaction) before reading its
  # stock_quantity, so two orders committing concurrently for the same variant
  # can't both read the same starting value and oversell it.
  def decrement_stock!
    order_items.includes(:product_variant).each do |item|
      variant = item.product_variant
      next unless variant

      variant.lock!
      variant.update_column(:stock_quantity, [variant.stock_quantity - item.quantity, 0].max)
    end
  end

  def restock!
    order_items.includes(:product_variant).each do |item|
      variant = item.product_variant
      next unless variant

      variant.lock!
      variant.increment!(:stock_quantity, item.quantity)
    end
  end

  def stock_committed?
    status.in?(COMMITTED_STATUSES)
  end

  # Only counts a coupon against its usage_limit once the order is actually
  # confirmed (paid, or placed as COD) — never at checkout time, so a failed
  # or abandoned payment doesn't burn a redemption nobody benefited from.
  # Locked for the same oversell-style race as decrement_stock! above — two
  # concurrent orders redeeming the last use of a limited coupon shouldn't
  # both be able to read times_used before either writes it back.
  def commit_coupon_usage!
    coupon = applied_coupon
    return unless coupon

    coupon.lock!
    coupon.increment!(:times_used)
  end

  def release_coupon_usage!
    coupon = applied_coupon
    return unless coupon

    coupon.lock!
    coupon.decrement!(:times_used)
  end

  def applied_coupon
    return nil if coupon_code.blank?

    @applied_coupon ||= Coupon.find_by(code: coupon_code)
  end
end
