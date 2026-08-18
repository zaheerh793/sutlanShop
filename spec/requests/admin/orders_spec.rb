require "rails_helper"

RSpec.describe "Admin::Orders", type: :request do
  before { sign_in create(:user, :admin) }

  describe "GET /admin/orders" do
    it "renders the HTML index" do
      create(:order)
      get admin_orders_path
      expect(response).to have_http_status(:ok)
    end

    describe "CSV export" do
      it "exports matching orders as CSV, respecting status/search filters" do
        matching = create(:order, status: :delivered, guest_email: "match@example.com")
        create(:order, status: :pending, guest_email: "other@example.com")

        get admin_orders_path(status: "delivered", format: :csv)

        expect(response.content_type).to include("text/csv")
        expect(response.body).to include(matching.order_number)
        expect(response.body).to include("match@example.com")
        expect(response.body).not_to include("other@example.com")
      end

      it "includes every matching order, not just the current page" do
        create_list(:order, 30, status: :pending)

        get admin_orders_path(status: "pending", format: :csv)

        expect(response.body.lines.count).to eq(31) # header + 30 rows
      end
    end
  end

  describe "PATCH /admin/orders/:id" do
    it "marks an order processing" do
      order = create(:order, status: :pending)
      patch admin_order_path(order), params: { status: "processing" }

      expect(order.reload).to be_processing
      expect(response).to redirect_to(admin_order_path(order))
    end

    it "marks an order shipped with tracking info and emails the customer" do
      order = create(:order, status: :processing)

      expect {
        patch admin_order_path(order), params: { status: "shipped", tracking_number: "TRACK123", shipping_carrier: "TCS" }
      }.to have_enqueued_mail(OrderMailer, :shipped)

      order.reload
      expect(order).to be_shipped
      expect(order.tracking_number).to eq("TRACK123")
      expect(order.shipping_carrier).to eq("TCS")
    end

    it "marks an order delivered" do
      order = create(:order, status: :shipped)
      patch admin_order_path(order), params: { status: "delivered" }
      expect(order.reload).to be_delivered
    end

    it "cancels an order" do
      order = create(:order, status: :pending)
      patch admin_order_path(order), params: { status: "cancelled" }
      expect(order.reload).to be_cancelled
    end

    it "rejects an unknown status transition" do
      order = create(:order, status: :pending)
      patch admin_order_path(order), params: { status: "teleported" }

      expect(order.reload).to be_pending
      expect(response).to redirect_to(admin_order_path(order))
    end
  end
end
