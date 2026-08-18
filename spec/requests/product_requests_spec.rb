require "rails_helper"

RSpec.describe "ProductRequests", type: :request do
  it "creates a product request" do
    expect {
      post product_request_path, params: { product_request: { product_name: "Linen duvet cover", email: "shopper@example.com" } }
    }.to change(ProductRequest, :count).by(1)

    expect(response).to redirect_to(new_product_request_path)
  end

  it "re-renders the form when invalid" do
    post product_request_path, params: { product_request: { product_name: "", email: "not-an-email" } }
    expect(response).to have_http_status(:unprocessable_entity)
  end

  it "prefills the product name from a search query" do
    get new_product_request_path, params: { product_name: "Egyptian cotton pillowcases" }
    expect(response.body).to include("Egyptian cotton pillowcases")
  end
end
