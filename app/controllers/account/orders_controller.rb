module Account
  class OrdersController < Account::BaseController
    def index
      @orders = current_user.orders.order(created_at: :desc).page(params[:page])
      render partial: "order_list", locals: { orders: @orders } if request.xhr?
    end

    def show
      @order = current_user.orders.find(params[:id])
    end

    def cancel
      @order = current_user.orders.find(params[:id])

      if @order.customer_cancellable?
        @order.cancel!
        redirect_to account_order_path(@order), notice: "Order cancelled."
      else
        redirect_to account_order_path(@order), alert: "This order can no longer be cancelled."
      end
    end
  end
end
