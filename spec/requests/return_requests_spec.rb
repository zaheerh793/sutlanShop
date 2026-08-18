require "rails_helper"

RSpec.describe "ReturnRequests (guest)", type: :request do
  it "creates a return request when the order number and email match" do
    order = create(:order, guest_email: "shopper@example.com", status: :delivered, delivered_at: 5.days.ago)

    expect {
      post return_requests_path, params: {
        order_number: order.order_number, email: "shopper@example.com",
        return_request: { reason: "Arrived damaged", resolution_type: "refund" }
      }
    }.to change(ReturnRequest, :count).by(1)

    expect(order.return_request).to be_pending
  end

  it "does not create a return request when the email doesn't match" do
    order = create(:order, guest_email: "shopper@example.com", status: :delivered, delivered_at: 5.days.ago)

    expect {
      post return_requests_path, params: {
        order_number: order.order_number, email: "someone-else@example.com",
        return_request: { reason: "Arrived damaged", resolution_type: "refund" }
      }
    }.not_to change(ReturnRequest, :count)

    expect(response).to have_http_status(:unprocessable_entity)
  end

  it "refuses when the order isn't eligible" do
    order = create(:order, guest_email: "shopper@example.com", status: :shipped)

    expect {
      post return_requests_path, params: {
        order_number: order.order_number, email: "shopper@example.com",
        return_request: { reason: "Arrived damaged", resolution_type: "refund" }
      }
    }.not_to change(ReturnRequest, :count)

    expect(response).to have_http_status(:unprocessable_entity)
  end
end
