require "rails_helper"

RSpec.describe "Coupons", type: :request do
  def add_item_to_cart(price: 100)
    product = create(:product, base_price: price)
    variant = create(:product_variant, product: product, stock_quantity: 10)
    post cart_items_path, params: { product_variant_id: variant.id }
    variant
  end

  it "applies a valid coupon to the session" do
    add_item_to_cart
    coupon = create(:coupon, code: "SAVE10", discount_type: :percentage, value: 10)

    post coupon_path, params: { code: "save10" }

    expect(session[:coupon_code]).to eq(coupon.code)
  end

  it "rejects an unknown coupon code" do
    add_item_to_cart
    post coupon_path, params: { code: "NOPE" }

    expect(session[:coupon_code]).to be_nil
  end

  it "rejects a coupon below its minimum subtotal" do
    add_item_to_cart(price: 50)
    create(:coupon, code: "BIGSPEND", minimum_subtotal: 500)

    post coupon_path, params: { code: "BIGSPEND" }

    expect(session[:coupon_code]).to be_nil
  end

  it "removes the applied coupon" do
    add_item_to_cart
    create(:coupon, code: "SAVE10")
    post coupon_path, params: { code: "SAVE10" }

    delete coupon_path

    expect(session[:coupon_code]).to be_nil
  end

  it "renders the updated cart summary via turbo_stream" do
    add_item_to_cart(price: 100)
    create(:coupon, code: "SAVE10", discount_type: :percentage, value: 10)

    post coupon_path, params: { code: "SAVE10" }, as: :turbo_stream

    expect(response).to have_http_status(:success)
    expect(response.body).to include("SAVE10")
  end

  it "shows an error flash via turbo_stream for a bogus coupon code" do
    add_item_to_cart(price: 100)

    post coupon_path, params: { code: "NOT-REAL" }, as: :turbo_stream

    expect(response.body).to include(%(target="flash"))
    expect(response.body).to include("isn&#39;t valid")
  end
end
