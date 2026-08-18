require "rails_helper"

RSpec.describe CartMergeService do
  let(:user) { create(:user) }
  let(:variant_a) { create(:product_variant, stock_quantity: 10) }
  let(:variant_b) { create(:product_variant, stock_quantity: 3) }

  it "does nothing when there is no guest session id" do
    expect { described_class.new(user: user, guest_session_id: nil).call }.not_to change(Cart, :count)
  end

  it "moves guest items into a newly created user cart" do
    guest_cart = create(:cart, session_id: "guest-1")
    create(:cart_item, cart: guest_cart, product_variant: variant_a, quantity: 2)

    described_class.new(user: user, guest_session_id: "guest-1").call

    expect(user.reload.cart.cart_items.sole.product_variant).to eq(variant_a)
    expect(Cart.exists?(guest_cart.id)).to be false
  end

  it "merges quantities when the user already has the same variant, capped at stock" do
    user_cart = create(:cart, user: user)
    create(:cart_item, cart: user_cart, product_variant: variant_b, quantity: 2)

    guest_cart = create(:cart, session_id: "guest-2")
    create(:cart_item, cart: guest_cart, product_variant: variant_b, quantity: 5)

    described_class.new(user: user, guest_session_id: "guest-2").call

    expect(user_cart.cart_items.sole.quantity).to eq(3) # capped at stock_quantity
  end

  it "keeps distinct variants as separate line items" do
    user_cart = create(:cart, user: user)
    create(:cart_item, cart: user_cart, product_variant: variant_a, quantity: 1)

    guest_cart = create(:cart, session_id: "guest-3")
    create(:cart_item, cart: guest_cart, product_variant: variant_b, quantity: 1)

    described_class.new(user: user, guest_session_id: "guest-3").call

    expect(user_cart.cart_items.count).to eq(2)
  end
end
