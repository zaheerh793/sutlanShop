require "rails_helper"

RSpec.describe "Subscribers", type: :request do
  it "creates a subscriber for a valid email" do
    expect {
      post subscribers_path, params: { email: "shopper@example.com" }
    }.to change(Subscriber, :count).by(1)

    expect(Subscriber.last.email).to eq("shopper@example.com")
  end

  it "does not error on an invalid email" do
    post subscribers_path, params: { email: "not-an-email" }
    expect(response).to redirect_to(root_path)
    expect(flash[:alert]).to be_present
    expect(Subscriber.count).to eq(0)
  end

  it "resubscribes an unsubscribed email instead of erroring" do
    create(:subscriber, email: "shopper@example.com", unsubscribed_at: Time.current)

    post subscribers_path, params: { email: "shopper@example.com" }

    expect(Subscriber.find_by(email: "shopper@example.com").unsubscribed_at).to be_nil
  end
end
