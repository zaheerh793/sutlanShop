require "rails_helper"

RSpec.describe Order, type: :model do
  it "assigns an order number automatically" do
    order = create(:order)
    expect(order.order_number).to match(/\AORD-[A-F0-9]+\z/)
  end

  it "requires a guest email when there is no user" do
    expect(build(:order, user: nil, guest_email: nil)).not_to be_valid
  end

  it "does not require a guest email when a user is present" do
    order = build(:order, user: create(:user), guest_email: nil)
    expect(order).to be_valid
  end

  describe "#mark_paid!" do
    it "marks the order paid and records the transaction id" do
      order = create(:order)
      order.mark_paid!(transaction_id: "TX123")

      expect(order.reload).to be_payment_paid
      expect(order).to be_paid
      expect(order.easypaisa_transaction_id).to eq("TX123")
      expect(order.paid_at).to be_present
    end

    it "is idempotent" do
      order = create(:order)
      order.mark_paid!(transaction_id: "TX123")
      first_paid_at = order.paid_at

      order.mark_paid!(transaction_id: "TX456")
      expect(order.reload.paid_at).to eq(first_paid_at)
      expect(order.easypaisa_transaction_id).to eq("TX123")
    end

    it "does not revive an order the customer already cancelled" do
      order = create(:order, status: :pending)
      order.cancel!

      order.mark_paid!(transaction_id: "TX123")

      expect(order.reload).to be_cancelled
      expect(order).not_to be_payment_paid
    end

    it "does not revive a refunded order" do
      order = create(:order)
      order.mark_paid!(transaction_id: "TX123")
      order.refund!

      order.mark_paid!(transaction_id: "TX456")

      expect(order.reload).to be_refunded
      expect(order.easypaisa_transaction_id).to eq("TX123")
    end

    it "does not decrement stock or commit coupon usage for a cancelled order" do
      coupon = create(:coupon, times_used: 0)
      variant = create(:product_variant, stock_quantity: 5)
      order = create(:order, status: :pending, coupon_code: coupon.code)
      create(:order_item, order: order, product_variant: variant, quantity: 2)
      order.cancel!

      order.mark_paid!(transaction_id: "TX123")

      expect(variant.reload.stock_quantity).to eq(5)
      expect(coupon.reload.times_used).to eq(0)
    end
  end

  describe "#mark_payment_failed!" do
    it "marks the payment failed without touching a paid order" do
      order = create(:order)
      order.mark_paid!(transaction_id: "TX123")

      order.mark_payment_failed!
      expect(order.reload).to be_payment_paid
    end

    it "marks an unpaid order as failed" do
      order = create(:order)
      order.mark_payment_failed!
      expect(order.reload).to be_payment_failed
    end

    it "emails the customer" do
      order = create(:order)
      expect { order.mark_payment_failed! }.to have_enqueued_mail(OrderMailer, :payment_failed).with(order)
    end

    it "does not re-email on a retried webhook call" do
      order = create(:order)
      order.mark_payment_failed!

      expect { order.mark_payment_failed! }.not_to have_enqueued_mail(OrderMailer, :payment_failed)
    end
  end

  describe "#mark_shipped!" do
    it "emails the customer the first time" do
      order = create(:order)
      expect { order.mark_shipped!(tracking_number: "TRACK123", shipping_carrier: "TCS") }
        .to have_enqueued_mail(OrderMailer, :shipped).with(order)
    end

    it "does not re-email when tracking info is corrected afterward" do
      order = create(:order)
      order.mark_shipped!(tracking_number: "TRACK123", shipping_carrier: "TCS")

      expect { order.mark_shipped!(tracking_number: "TRACK456") }.not_to have_enqueued_mail(OrderMailer, :shipped)
      expect(order.reload.tracking_number).to eq("TRACK456")
    end
  end

  describe "#mark_delivered!" do
    it "marks a cash-on-delivery order as paid, since payment happens at the door" do
      order = create(:order, payment_method: :cash_on_delivery, payment_status: :awaiting_payment, status: :shipped)
      order.mark_delivered!

      expect(order.reload).to be_delivered
      expect(order).to be_payment_paid
    end

    it "does not touch payment_status for an already-paid EasyPaisa order" do
      order = create(:order, payment_method: :easypaisa, payment_status: :paid, status: :shipped)
      order.mark_delivered!

      expect(order.reload).to be_delivered
      expect(order).to be_payment_paid
    end

    it "does not mark a refunded cash-on-delivery order paid again" do
      order = create(:order, payment_method: :cash_on_delivery, payment_status: :refunded, status: :shipped)
      order.mark_delivered!

      expect(order.reload).to be_delivered
      expect(order).to be_payment_refunded
    end
  end

  describe "#customer_cancellable?" do
    it "is true while pending, paid, or processing" do
      expect(build(:order, status: :pending)).to be_customer_cancellable
      expect(build(:order, status: :paid)).to be_customer_cancellable
      expect(build(:order, status: :processing)).to be_customer_cancellable
    end

    it "is false once shipped, delivered, cancelled, or refunded" do
      expect(build(:order, status: :shipped)).not_to be_customer_cancellable
      expect(build(:order, status: :delivered)).not_to be_customer_cancellable
      expect(build(:order, status: :cancelled)).not_to be_customer_cancellable
      expect(build(:order, status: :refunded)).not_to be_customer_cancellable
    end
  end

  describe "#return_requestable?" do
    it "is true once delivered and within the return window, with no existing request" do
      order = build(:order, status: :delivered, delivered_at: 5.days.ago)
      expect(order).to be_return_requestable
    end

    it "is false past the return window" do
      order = build(:order, status: :delivered, delivered_at: (Order::RETURN_WINDOW_DAYS + 1).days.ago)
      expect(order).not_to be_return_requestable
    end

    it "is false if not delivered" do
      order = build(:order, status: :shipped, delivered_at: nil)
      expect(order).not_to be_return_requestable
    end

    it "is false once a return request already exists" do
      order = create(:order, status: :delivered, delivered_at: 5.days.ago)
      create(:return_request, order: order)
      expect(order.reload).not_to be_return_requestable
    end
  end

  describe "#email_matches?" do
    it "matches case-insensitively" do
      order = build(:order, guest_email: "Shopper@Example.com")
      expect(order.email_matches?("shopper@example.com")).to be true
      expect(order.email_matches?("someone-else@example.com")).to be false
    end
  end

  describe "coupon usage tracking" do
    it "commits usage on cash-on-delivery placement and releases it on cancellation" do
      coupon = create(:coupon, times_used: 0)
      order = create(:order, payment_method: :cash_on_delivery, coupon_code: coupon.code)

      order.place_cash_on_delivery!
      expect(coupon.reload.times_used).to eq(1)

      order.cancel!
      expect(coupon.reload.times_used).to eq(0)
    end

    it "commits usage when payment is confirmed and releases it on refund" do
      coupon = create(:coupon, times_used: 0)
      order = create(:order, coupon_code: coupon.code)

      order.mark_paid!(transaction_id: "TX123")
      expect(coupon.reload.times_used).to eq(1)

      order.refund!
      expect(coupon.reload.times_used).to eq(0)
    end

    it "never commits usage for an order that was only ever pending" do
      coupon = create(:coupon, times_used: 0)
      order = create(:order, coupon_code: coupon.code)

      order.cancel!
      expect(coupon.reload.times_used).to eq(0)
    end
  end
end
