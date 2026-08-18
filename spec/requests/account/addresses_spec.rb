require "rails_helper"

RSpec.describe "Account::Addresses", type: :request do
  let(:user) { create(:user) }
  let(:address_params) do
    { full_name: "Jane Doe", line1: "123 Main St", city: "Lahore", postal_code: "54000", country: "PK", phone: "03001234567" }
  end

  before { sign_in user }

  it "creates an address and marks the first one default automatically" do
    post account_addresses_path, params: { address: address_params }
    expect(user.addresses.sole).to be_default
  end

  it "only allows one default address at a time" do
    first = create(:address, user: user, default: true)
    post account_addresses_path, params: { address: address_params.merge(default: "1") }

    expect(first.reload).not_to be_default
    expect(user.addresses.where(default: true).count).to eq(1)
  end

  it "scopes destroy to the current user's own addresses" do
    other_address = create(:address, user: create(:user))
    delete account_address_path(other_address)
    expect(response).to have_http_status(:not_found)
  end
end
