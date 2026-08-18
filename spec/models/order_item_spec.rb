require "rails_helper"

RSpec.describe OrderItem, type: :model do
  describe ".build_from_cart_item" do
    it "snapshots product, variant, and pricing details" do
      cart = create(:cart)
      variant = create(:product_variant, color: "Sage")
      cart_item = create(:cart_item, cart: cart, product_variant: variant, quantity: 2, unit_price: 40.00)

      item = OrderItem.build_from_cart_item(cart_item)

      expect(item.product).to eq(variant.product)
      expect(item.product_variant).to eq(variant)
      expect(item.product_title).to eq(variant.product.title)
      expect(item.variant_description).to eq(variant.label)
      expect(item.quantity).to eq(2)
      expect(item.total).to eq(80.00)
    end
  end
end
