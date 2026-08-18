require "rails_helper"

RSpec.describe "Admin::ReturnRequests", type: :request do
  before { sign_in create(:user, :admin) }

  it "lists return requests" do
    order = create(:order, status: :delivered, delivered_at: 5.days.ago)
    create(:return_request, order: order, reason: "Wrong color")
    get admin_return_requests_path
    expect(response.body).to include("Wrong color")
  end

  it "filters by status" do
    pending_order = create(:order, status: :delivered, delivered_at: 5.days.ago)
    approved_order = create(:order, status: :delivered, delivered_at: 5.days.ago)
    create(:return_request, order: pending_order, reason: "Pending one", status: :pending)
    create(:return_request, order: approved_order, reason: "Approved one", status: :approved)

    get admin_return_requests_path(status: "approved")

    expect(response.body).to include("Approved one")
    expect(response.body).not_to include("Pending one")
  end

  it "approves a return request" do
    order = create(:order, status: :delivered, delivered_at: 5.days.ago)
    request = create(:return_request, order: order, status: :pending)

    patch admin_return_request_path(request), params: { status: "approved" }

    expect(request.reload).to be_approved
  end

  it "rejects an invalid status transition" do
    order = create(:order, status: :delivered, delivered_at: 5.days.ago)
    request = create(:return_request, order: order, status: :pending)

    patch admin_return_request_path(request), params: { status: "not-a-real-status" }

    expect(request.reload).to be_pending
  end
end
