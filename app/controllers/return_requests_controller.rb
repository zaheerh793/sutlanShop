# Guest counterpart to Account::ReturnRequestsController. There's no session-based
# ownership check for a guest order (no GET page to view one — only the POST result
# of a lookup), so this re-verifies order_number+email itself and re-renders the same
# order_lookups templates rather than redirecting anywhere, since there's nowhere to
# redirect to without asking the guest to look their order up again.
class ReturnRequestsController < ApplicationController
  before_action -> { set_meta_tags noindex: true }

  def create
    @order = Order.find_by(order_number: params[:order_number].to_s.strip)

    if @order.nil? || !@order.email_matches?(params[:email])
      flash.now[:alert] = "We couldn't find an order with that number and email."
      render "order_lookups/new", status: :unprocessable_entity and return
    end

    unless @order.return_requestable?
      flash.now[:alert] = "This order isn't eligible for a return request."
      render "order_lookups/create", status: :unprocessable_entity and return
    end

    @return_request = @order.build_return_request(return_request_params)
    if @return_request.save
      flash.now[:notice] = "Return request submitted — we'll email you once it's reviewed."
      render "order_lookups/create"
    else
      render "order_lookups/create", status: :unprocessable_entity
    end
  end

  private

  def return_request_params
    params.require(:return_request).permit(:reason, :resolution_type)
  end
end
