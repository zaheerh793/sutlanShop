require "rails_helper"

RSpec.describe Subscriber, type: :model do
  it "normalizes the email to lowercase" do
    subscriber = create(:subscriber, email: "Shopper@Example.com")
    expect(subscriber.email).to eq("shopper@example.com")
  end

  it "rejects a duplicate email" do
    create(:subscriber, email: "shopper@example.com")
    expect(build(:subscriber, email: "shopper@example.com")).not_to be_valid
  end

  it "rejects an invalid email" do
    expect(build(:subscriber, email: "not-an-email")).not_to be_valid
  end

  describe ".active" do
    it "excludes unsubscribed rows" do
      active = create(:subscriber)
      create(:subscriber, email: "gone@example.com", unsubscribed_at: Time.current)

      expect(Subscriber.active).to contain_exactly(active)
    end
  end
end
