class OrderLookupsController < ApplicationController
  before_action -> { set_meta_tags noindex: true }

  def new
  end

  def create
    @order = Order.find_by(order_number: params[:order_number].to_s.strip)

    if @order.nil? || !@order.email_matches?(params[:email])
      @order = nil
      flash.now[:alert] = "We couldn't find an order with that number and email."
      render :new, status: :unprocessable_entity
    end
  end
end
