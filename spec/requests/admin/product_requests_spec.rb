require "rails_helper"

RSpec.describe "Admin::ProductRequests", type: :request do
  before { sign_in create(:user, :admin) }

  it "lists product requests" do
    create(:product_request, product_name: "Linen duvet cover")
    get admin_product_requests_path
    expect(response.body).to include("Linen duvet cover")
  end

  it "filters by status" do
    create(:product_request, product_name: "Pending one", status: :pending)
    create(:product_request, product_name: "Fulfilled one", status: :fulfilled)

    get admin_product_requests_path(status: "fulfilled")

    expect(response.body).to include("Fulfilled one")
    expect(response.body).not_to include("Pending one")
  end

  it "updates the status" do
    request = create(:product_request, status: :pending)
    patch admin_product_request_path(request), params: { status: "reviewed" }
    expect(request.reload).to be_reviewed
  end

  it "deletes a request" do
    request = create(:product_request)
    expect { delete admin_product_request_path(request) }.to change(ProductRequest, :count).by(-1)
  end
end
