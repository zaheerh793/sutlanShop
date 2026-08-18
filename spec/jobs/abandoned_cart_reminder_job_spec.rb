require "rails_helper"

RSpec.describe AbandonedCartReminderJob, type: :job do
  let(:user) { create(:user) }
  let(:cart) { create(:cart, user: user) }

  it "sends the reminder when the cart is unchanged and still has items" do
    cart_item = create(:cart_item, cart: cart)
    cart.reload

    expect {
      described_class.perform_now(cart.id, cart.updated_at)
    }.to have_enqueued_mail(CartMailer, :abandoned).with(cart)

    expect(cart.reload.abandoned_email_sent_at).to be_present
  end

  it "does not send if the cart was touched again after scheduling" do
    create(:cart_item, cart: cart)
    stale_timestamp = 1.hour.ago
    create(:cart_item, cart: cart, product_variant: create(:product_variant))

    expect {
      described_class.perform_now(cart.id, stale_timestamp)
    }.not_to have_enqueued_mail(CartMailer, :abandoned)
  end

  it "does not send if the cart is now empty (converted or cleared)" do
    create(:cart_item, cart: cart)
    cart.reload
    updated_at = cart.updated_at
    cart.cart_items.destroy_all

    expect {
      described_class.perform_now(cart.id, updated_at)
    }.not_to have_enqueued_mail(CartMailer, :abandoned)
  end

  it "does not send for a guest cart" do
    guest_cart = create(:cart, user: nil)
    create(:cart_item, cart: guest_cart)
    guest_cart.reload

    expect {
      described_class.perform_now(guest_cart.id, guest_cart.updated_at)
    }.not_to have_enqueued_mail(CartMailer, :abandoned)
  end

  it "does not send twice for the same cart" do
    create(:cart_item, cart: cart)
    cart.reload
    described_class.perform_now(cart.id, cart.updated_at)

    expect {
      described_class.perform_now(cart.id, cart.reload.updated_at)
    }.not_to have_enqueued_mail(CartMailer, :abandoned)
  end
end
