require "rails_helper"

RSpec.describe "Checkouts", type: :request do
  let(:variant) { create(:product_variant, stock_quantity: 10) }

  around do |example|
    original_store_id = ENV["EASYPAISA_STORE_ID"]
    original_hash_key = ENV["EASYPAISA_HASH_KEY"]
    ENV["EASYPAISA_STORE_ID"] = "12345"
    ENV["EASYPAISA_HASH_KEY"] = "0123456789abcdef"
    example.run
    ENV["EASYPAISA_STORE_ID"] = original_store_id
    ENV["EASYPAISA_HASH_KEY"] = original_hash_key
  end

  describe "GET /checkout/new" do
    it "redirects to the cart when empty" do
      get new_checkout_path
      expect(response).to redirect_to(cart_path)
    end

    it "renders the address form when the cart has items" do
      post cart_items_path, params: { product_variant_id: variant.id, quantity: 1 }
      get new_checkout_path
      expect(response).to have_http_status(:ok)
    end

    it "associates the guest email label with its input" do
      post cart_items_path, params: { product_variant_id: variant.id, quantity: 1 }
      get new_checkout_path

      expect(response.body).to include('for="guest_email"')
      expect(response.body).to include('id="guest_email"')
    end
  end

  describe "POST /checkout" do
    before { post cart_items_path, params: { product_variant_id: variant.id, quantity: 2 } }

    let(:address_params) do
      { full_name: "Jane Doe", line1: "123 Main St", city: "Lahore", postal_code: "54000", country: "PK", phone: "03001234567" }
    end

    it "creates an order and redirects to the EasyPaisa gateway form" do
      expect {
        post checkout_path, params: { address: address_params, guest_email: "shopper@example.com" }
      }.to change(Order, :count).by(1).and change(OrderItem, :count).by(1)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("easypay")

      order = Order.last
      expect(order.guest_email).to eq("shopper@example.com")
      expect(order.total_amount).to eq(order.subtotal + order.shipping_amount)
    end

    it "re-renders the form when the address is invalid" do
      post checkout_path, params: { address: address_params.merge(full_name: ""), guest_email: "shopper@example.com" }
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "requires a guest email when not signed in" do
      post checkout_path, params: { address: address_params }
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "bounces back to the cart and clamps the quantity if stock dropped below what's in the cart" do
      variant.update!(stock_quantity: 1)

      expect {
        post checkout_path, params: { address: address_params, guest_email: "shopper@example.com" }
      }.not_to change(Order, :count)

      expect(response).to redirect_to(cart_path)
      expect(CartItem.find_by(product_variant: variant).quantity).to eq(1)
    end

    it "removes the cart item entirely if the variant sold out completely" do
      variant.update!(stock_quantity: 0)

      post checkout_path, params: { address: address_params, guest_email: "shopper@example.com" }

      expect(response).to redirect_to(cart_path)
      expect(CartItem.find_by(product_variant: variant)).to be_nil
    end

    context "with a saved address" do
      let(:user) { create(:user) }
      let(:saved_address) { create(:address, user: user, full_name: "Saved Jane") }

      before do
        # Sign in first, then add to cart — matches a real returning customer.
        # Signing in *after* the outer before block's guest add-to-cart would
        # orphan that guest cart (session regenerates on login); the app
        # already handles that case for real logins via CartMergeService in
        # Users::SessionsController, which the `sign_in` test helper bypasses.
        sign_in user
        saved_address
        post cart_items_path, params: { product_variant_id: variant.id, quantity: 2 }
      end

      it "uses the selected saved address without creating a new one" do
        expect {
          post checkout_path, params: { address_id: saved_address.id }
        }.to change(Order, :count).by(1).and change(Address, :count).by(0)

        expect(Order.last.shipping_address).to eq(saved_address)
      end

      it "still creates a new address when 'new' is selected with fresh details" do
        expect {
          post checkout_path, params: { address_id: "new", address: address_params }
        }.to change(Address, :count).by(1)

        expect(Order.last.shipping_address.full_name).to eq("Jane Doe")
      end

      it "404s when selecting an address that belongs to someone else" do
        other_address = create(:address, user: create(:user))

        post checkout_path, params: { address_id: other_address.id }

        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "GET /checkout/confirmation/:order_number" do
    before { post cart_items_path, params: { product_variant_id: variant.id, quantity: 1 } }

    let(:address_params) do
      { full_name: "Jane Doe", line1: "123 Main St", city: "Lahore", postal_code: "54000", country: "PK", phone: "03001234567" }
    end

    it "is visible from the session that created the order" do
      post checkout_path, params: { address: address_params, guest_email: "shopper@example.com" }
      order = Order.last

      get checkout_confirmation_path(order.order_number)
      expect(response).to have_http_status(:ok)
    end

    it "is not visible to a request that never created it (no shared session)" do
      other_order = create(:order, order_number: "ORD-OTHERGUY1")

      get checkout_confirmation_path(other_order.order_number)
      expect(response).to redirect_to(root_path)
    end
  end
end
