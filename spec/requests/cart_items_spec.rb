require "rails_helper"

RSpec.describe "CartItems", type: :request do
  let(:product) { create(:product) }
  let(:variant) { create(:product_variant, product: product, stock_quantity: 5) }

  describe "POST /cart_items" do
    it "creates a guest cart and adds the item" do
      expect {
        post cart_items_path, params: { product_variant_id: variant.id, quantity: 1 }
      }.to change(Cart, :count).by(1).and change(CartItem, :count).by(1)

      expect(response).to redirect_to(cart_path)
    end

    it "adds to an existing line item instead of duplicating it" do
      post cart_items_path, params: { product_variant_id: variant.id, quantity: 1 }
      expect {
        post cart_items_path, params: { product_variant_id: variant.id, quantity: 2 }
      }.not_to change(CartItem, :count)

      expect(CartItem.last.quantity).to eq(3)
    end

    it "caps quantity at available stock" do
      post cart_items_path, params: { product_variant_id: variant.id, quantity: 99 }
      expect(CartItem.last.quantity).to eq(5)
    end
  end

  describe "PATCH /cart_items/:id" do
    it "updates the quantity" do
      post cart_items_path, params: { product_variant_id: variant.id, quantity: 1 }
      item = CartItem.last

      patch cart_item_path(item), params: { quantity: 3 }
      expect(item.reload.quantity).to eq(3)
    end

    it "removes the item when quantity drops to zero" do
      post cart_items_path, params: { product_variant_id: variant.id, quantity: 1 }
      item = CartItem.last

      expect { patch cart_item_path(item), params: { quantity: 0 } }.to change(CartItem, :count).by(-1)
    end
  end

  describe "DELETE /cart_items/:id" do
    it "removes the item" do
      post cart_items_path, params: { product_variant_id: variant.id, quantity: 1 }
      item = CartItem.last

      expect { delete cart_item_path(item) }.to change(CartItem, :count).by(-1)
    end
  end
end
