require "rails_helper"

RSpec.describe Address, type: :model do
  it "is valid without a user (guest checkout)" do
    expect(build(:address, user: nil)).to be_valid
  end

  it "requires the core fields" do
    address = build(:address, full_name: nil, line1: nil, city: nil, postal_code: nil, phone: nil)
    expect(address).not_to be_valid
    expect(address.errors.attribute_names).to include(:full_name, :line1, :city, :postal_code, :phone)
  end
end
