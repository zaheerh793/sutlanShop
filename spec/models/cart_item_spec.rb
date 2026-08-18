require "rails_helper"

RSpec.describe CartItem, type: :model do
  describe "abandoned cart reminder scheduling" do
    it "schedules a reminder job when a logged-in user's cart item is created" do
      cart = create(:cart, user: create(:user))

      expect {
        create(:cart_item, cart: cart)
      }.to have_enqueued_job(AbandonedCartReminderJob).with(cart.id, kind_of(ActiveSupport::TimeWithZone))
        .on_queue("default")
    end

    it "does not schedule a reminder for a guest cart" do
      cart = create(:cart, user: nil)

      expect {
        create(:cart_item, cart: cart)
      }.not_to have_enqueued_job(AbandonedCartReminderJob)
    end
  end
end
