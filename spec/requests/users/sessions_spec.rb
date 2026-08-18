require "rails_helper"

RSpec.describe "Users::Sessions", type: :request do
  it "merges the guest cart into the account cart on sign in" do
    variant = create(:product_variant, stock_quantity: 10)
    post cart_items_path, params: { product_variant_id: variant.id, quantity: 2 }

    user = create(:user, password: "password123", password_confirmation: "password123")

    post user_session_path, params: { user: { email: user.email, password: "password123" } }

    expect(user.reload.cart.cart_items.sole.quantity).to eq(2)
  end
end
