module Account
  class ReturnRequestsController < Account::BaseController
    before_action :set_order

    def new
      redirect_unless_eligible and return
      @return_request = @order.build_return_request
    end

    def create
      redirect_unless_eligible and return

      @return_request = @order.build_return_request(return_request_params)
      if @return_request.save
        redirect_to account_order_path(@order), notice: "Return request submitted — we'll email you once it's reviewed."
      else
        render :new, status: :unprocessable_entity
      end
    end

    private

    def set_order
      @order = current_user.orders.find(params[:order_id])
    end

    def redirect_unless_eligible
      return false if @order.return_requestable?

      redirect_to account_order_path(@order), alert: "This order isn't eligible for a return request."
      true
    end

    def return_request_params
      params.require(:return_request).permit(:reason, :resolution_type)
    end
  end
end
