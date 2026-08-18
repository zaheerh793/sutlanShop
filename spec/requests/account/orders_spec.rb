require "rails_helper"

RSpec.describe "Account::Orders", type: :request do
  it "redirects signed-out visitors to sign in" do
    get account_orders_path
    expect(response).to redirect_to(new_user_session_path)
  end

  it "lists only the current user's orders" do
    user = create(:user)
    other_user = create(:user)
    mine = create(:order, user: user)
    create(:order, user: other_user)

    sign_in user
    get account_orders_path

    expect(response.body).to include(mine.order_number)
  end

  it "404s when viewing another user's order" do
    user = create(:user)
    other_order = create(:order, user: create(:user))

    sign_in user
    get account_order_path(other_order)
    expect(response).to have_http_status(:not_found)
  end

  describe "PATCH cancel" do
    it "cancels a still-pending order" do
      user = create(:user)
      order = create(:order, user: user, status: :pending)

      sign_in user
      patch cancel_account_order_path(order)

      expect(order.reload).to be_cancelled
      expect(response).to redirect_to(account_order_path(order))
    end

    it "refuses to cancel an order that has already shipped" do
      user = create(:user)
      order = create(:order, user: user, status: :shipped)

      sign_in user
      patch cancel_account_order_path(order)

      expect(order.reload).to be_shipped
    end

    it "404s when cancelling another user's order" do
      user = create(:user)
      other_order = create(:order, user: create(:user), status: :pending)

      sign_in user
      patch cancel_account_order_path(other_order)

      expect(response).to have_http_status(:not_found)
      expect(other_order.reload).to be_pending
    end
  end
end
