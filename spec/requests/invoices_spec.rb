require "rails_helper"

RSpec.describe "Invoices", type: :request do
  let(:order) { create(:order, guest_email: "shopper@example.com") }

  before { create(:order_item, order: order) }

  it "is downloadable by the order's owner when signed in" do
    user = create(:user)
    order.update!(user: user, guest_email: nil)
    sign_in user

    get order_invoice_path(order.order_number)

    expect(response).to have_http_status(:ok)
    expect(response.content_type).to include("application/pdf")
  end

  it "404s for a different signed-in user" do
    order.update!(user: create(:user), guest_email: nil)
    sign_in create(:user)

    get order_invoice_path(order.order_number)

    expect(response).to redirect_to(root_path)
  end

  it "is downloadable by a guest via the order-tracking email verification" do
    get order_invoice_path(order.order_number, email: "shopper@example.com")

    expect(response).to have_http_status(:ok)
    expect(response.content_type).to include("application/pdf")
  end

  it "rejects a guest with the wrong email" do
    get order_invoice_path(order.order_number, email: "someone-else@example.com")

    expect(response).to redirect_to(root_path)
  end

  it "is downloadable via the session a real guest checkout establishes, with no email param needed" do
    variant = create(:product_variant, stock_quantity: 10)
    post cart_items_path, params: { product_variant_id: variant.id, quantity: 1 }
    post checkout_path, params: {
      address_id: "new",
      address: { full_name: "Jane Doe", line1: "123 Main St", city: "Lahore", postal_code: "54000", country: "PK", phone: "03001234567" },
      guest_email: "shopper2@example.com", payment_method: "cash_on_delivery"
    }
    guest_order = Order.find_by!(guest_email: "shopper2@example.com")

    get order_invoice_path(guest_order.order_number)

    expect(response).to have_http_status(:ok)
    expect(response.content_type).to include("application/pdf")
  end

  it "is not accessible with no session and no email param" do
    get order_invoice_path(order.order_number)
    expect(response).to redirect_to(root_path)
  end

  it "produces a real, non-empty PDF" do
    get order_invoice_path(order.order_number, email: "shopper@example.com")

    expect(response.body).to start_with("%PDF")
    expect(response.body.bytesize).to be > 500
  end
end
