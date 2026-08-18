require "rails_helper"

RSpec.describe "Account::ReturnRequests", type: :request do
  it "redirects signed-out visitors to sign in" do
    order = create(:order, status: :delivered, delivered_at: 5.days.ago)
    get new_account_order_return_request_path(order)
    expect(response).to redirect_to(new_user_session_path)
  end

  describe "GET new" do
    it "redirects with an alert when the order isn't eligible" do
      user = create(:user)
      order = create(:order, user: user, status: :shipped)

      sign_in user
      get new_account_order_return_request_path(order)

      expect(response).to redirect_to(account_order_path(order))
    end
  end

  describe "POST create" do
    it "creates a return request for a delivered order within the window" do
      user = create(:user)
      order = create(:order, user: user, status: :delivered, delivered_at: 5.days.ago)

      sign_in user
      expect {
        post account_order_return_request_path(order), params: { return_request: { reason: "Wrong size", resolution_type: "exchange" } }
      }.to change(ReturnRequest, :count).by(1)

      expect(response).to redirect_to(account_order_path(order))
      expect(order.return_request).to be_pending
      expect(order.return_request).to be_exchange
    end

    it "refuses when the order isn't eligible" do
      user = create(:user)
      order = create(:order, user: user, status: :shipped)

      sign_in user
      expect {
        post account_order_return_request_path(order), params: { return_request: { reason: "Wrong size", resolution_type: "refund" } }
      }.not_to change(ReturnRequest, :count)
    end

    it "404s when the order belongs to another user" do
      user = create(:user)
      other_order = create(:order, user: create(:user), status: :delivered, delivered_at: 5.days.ago)

      sign_in user
      post account_order_return_request_path(other_order), params: { return_request: { reason: "Wrong size", resolution_type: "refund" } }

      expect(response).to have_http_status(:not_found)
    end
  end
end
