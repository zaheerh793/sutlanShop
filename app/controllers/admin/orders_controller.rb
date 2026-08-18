module Admin
  class OrdersController < Admin::BaseController
    before_action :set_order, only: [:show, :update]

    def index
      @orders = Order.includes(:user).order(created_at: :desc)
      @orders = @orders.where(status: params[:status]) if params[:status].present?

      if params[:q].present?
        @orders = @orders.where("order_number ILIKE :q OR guest_email ILIKE :q", q: "%#{params[:q]}%")
      end

      respond_to do |format|
        format.html { @orders = @orders.page(params[:page]) }
        format.csv { send_data orders_csv(@orders), filename: "orders-#{Date.current.iso8601}.csv" }
      end
    end

    def show
      @order_items = @order.order_items.includes(:product, :product_variant)
    end

    def update
      case params[:status]
      when "processing" then @order.mark_processing!
      when "shipped" then @order.mark_shipped!(tracking_number: params[:tracking_number], shipping_carrier: params[:shipping_carrier])
      when "delivered" then @order.mark_delivered!
      when "cancelled" then @order.cancel!
      when "refunded" then @order.refund!
      else
        return redirect_to admin_order_path(@order), alert: "Unknown status transition."
      end

      redirect_to admin_order_path(@order), notice: "Order updated."
    rescue ActiveRecord::RecordInvalid => e
      redirect_to admin_order_path(@order), alert: e.message
    end

    private

    def orders_csv(orders)
      CSV.generate(headers: true) do |csv|
        csv << ["Order Number", "Placed", "Customer Email", "Status", "Payment Method", "Payment Status",
                "Subtotal", "Shipping", "Discount", "Total", "Tracking Number", "Shipping Carrier"]
        orders.find_each do |order|
          csv << [
            order.order_number,
            order.created_at.strftime("%Y-%m-%d %H:%M"),
            order.email_for_receipt,
            order.status,
            order.payment_method,
            order.payment_status,
            order.subtotal,
            order.shipping_amount,
            order.discount_amount,
            order.total_amount,
            order.tracking_number,
            order.shipping_carrier
          ]
        end
      end
    end

    def set_order
      @order = Order.find(params[:id])
    end
  end
end
