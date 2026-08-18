require "rails_helper"

RSpec.describe "Admin::Coupons", type: :request do
  before { sign_in create(:user, :admin) }

  it "lists coupons" do
    create(:coupon, code: "SAVE10")
    get admin_coupons_path
    expect(response.body).to include("SAVE10")
  end

  it "creates a coupon" do
    expect {
      post admin_coupons_path, params: { coupon: { code: "WELCOME10", discount_type: "percentage", value: "10", active: "1" } }
    }.to change(Coupon, :count).by(1)

    expect(response).to redirect_to(admin_coupons_path)
  end

  it "re-renders the form when invalid" do
    post admin_coupons_path, params: { coupon: { code: "", discount_type: "percentage", value: "10" } }
    expect(response).to have_http_status(:unprocessable_entity)
  end

  it "updates a coupon" do
    coupon = create(:coupon, active: true)
    patch admin_coupon_path(coupon), params: { coupon: { active: "0" } }
    expect(coupon.reload.active?).to be false
  end

  it "deletes a coupon" do
    coupon = create(:coupon)
    expect { delete admin_coupon_path(coupon) }.to change(Coupon, :count).by(-1)
  end
end
