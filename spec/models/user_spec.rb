require "rails_helper"

RSpec.describe User, type: :model do
  it "defaults to the customer role" do
    expect(create(:user).role).to eq("customer")
  end

  it "supports the admin role" do
    expect(create(:user, :admin)).to be_admin
  end

  describe "#full_name" do
    it "combines first and last name" do
      user = build(:user, first_name: "Jane", last_name: "Doe")
      expect(user.full_name).to eq("Jane Doe")
    end

    it "falls back to email when names are blank" do
      user = build(:user, first_name: nil, last_name: nil, email: "jane@example.com")
      expect(user.full_name).to eq("jane@example.com")
    end
  end
end
