require "rails_helper"

RSpec.describe "OrderLookups", type: :request do
  it "finds a guest order by number and matching email" do
    order = create(:order, guest_email: "shopper@example.com")

    post order_lookup_path, params: { order_number: order.order_number, email: "shopper@example.com" }

    expect(response.body).to include(order.order_number)
  end

  it "matches the email case-insensitively" do
    order = create(:order, guest_email: "shopper@example.com")

    post order_lookup_path, params: { order_number: order.order_number, email: "SHOPPER@example.com" }

    expect(response.body).to include(order.order_number)
  end

  it "does not reveal an order when the email doesn't match" do
    order = create(:order, guest_email: "shopper@example.com")

    post order_lookup_path, params: { order_number: order.order_number, email: "someone-else@example.com" }

    expect(response.body).not_to include(order.order_number)
    expect(response).to have_http_status(:unprocessable_entity)
  end

  it "handles an unknown order number without erroring" do
    post order_lookup_path, params: { order_number: "ORD-DOESNOTEXIST", email: "shopper@example.com" }
    expect(response).to have_http_status(:unprocessable_entity)
  end
end
