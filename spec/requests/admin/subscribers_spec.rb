require "rails_helper"

RSpec.describe "Admin::Subscribers", type: :request do
  before { sign_in create(:user, :admin) }

  it "lists subscribers" do
    create(:subscriber, email: "shopper@example.com")
    get admin_subscribers_path
    expect(response.body).to include("shopper@example.com")
  end
end
