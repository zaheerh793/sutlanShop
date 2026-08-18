require "rails_helper"

RSpec.describe Cart, type: :model do
  describe "#total_quantity" do
    it "sums quantities across items" do
      cart = create(:cart)
      create(:cart_item, cart: cart, quantity: 2)
      create(:cart_item, cart: cart, quantity: 3)
      expect(cart.total_quantity).to eq(5)
    end
  end

  describe "#subtotal" do
    it "sums line totals across items" do
      cart = create(:cart)
      create(:cart_item, cart: cart, quantity: 2, unit_price: 10.00)
      create(:cart_item, cart: cart, quantity: 1, unit_price: 25.00)
      expect(cart.subtotal).to eq(45.00)
    end
  end
end
