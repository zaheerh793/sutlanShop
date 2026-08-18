require "rails_helper"

RSpec.describe ProductRequest, type: :model do
  it "normalizes the email to lowercase" do
    request = create(:product_request, email: "Shopper@Example.com")
    expect(request.email).to eq("shopper@example.com")
  end

  it "requires a product name" do
    expect(build(:product_request, product_name: nil)).not_to be_valid
  end

  it "requires a valid email" do
    expect(build(:product_request, email: "not-an-email")).not_to be_valid
  end

  it "defaults to pending status" do
    expect(create(:product_request)).to be_pending
  end
end
