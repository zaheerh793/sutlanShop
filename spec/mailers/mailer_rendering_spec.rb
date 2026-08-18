# Every mailer here uses ApplicationHelper methods (money, in particular).
# Mailer views don't auto-include ApplicationHelper in this Rails version, so
# a `have_enqueued_mail`-only spec (which never renders the view) would pass
# even if every one of these silently raised NoMethodError the moment Sidekiq
# actually tried to render and send it — which is exactly what happened here
# before ApplicationMailer got `helper :application`. These specs force a
# real render so that regression can't come back unnoticed.
require "rails_helper"

RSpec.describe "Mailer rendering", type: :mailer do
  it "renders OrderMailer#confirmation" do
    order = create(:order)
    create(:order_item, order: order)
    expect(OrderMailer.confirmation(order).body.to_s).to include("Rs.")
  end

  it "renders OrderMailer#shipped" do
    order = create(:order)
    expect(OrderMailer.shipped(order).body.to_s).to include(order.order_number)
  end

  it "renders OrderMailer#payment_failed" do
    order = create(:order)
    expect(OrderMailer.payment_failed(order).body.to_s).to include(order.order_number)
  end

  it "renders OrderMailer#return_request_updated" do
    order = create(:order, status: :delivered, delivered_at: 1.day.ago)
    return_request = create(:return_request, order: order, status: :approved)
    expect(OrderMailer.return_request_updated(return_request).body.to_s).to include(order.order_number)
  end

  it "renders ProductQuestionMailer#answered" do
    question = create(:product_question, answer: "Yes, true to size")
    expect(ProductQuestionMailer.answered(question).body.to_s).to include("Yes, true to size")
  end

  it "renders StockAlertMailer#back_in_stock" do
    variant = create(:product_variant)
    stock_alert = StockAlert.create!(product_variant: variant, email: "shopper@example.com")
    expect(StockAlertMailer.back_in_stock(stock_alert).body.to_s).to include(variant.product.title)
  end

  it "renders CartMailer#abandoned" do
    cart = create(:cart, user: create(:user))
    create(:cart_item, cart: cart)
    expect(CartMailer.abandoned(cart).body.to_s).to include("Rs.")
  end
end
