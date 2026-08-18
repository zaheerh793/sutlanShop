# Serves the downloadable invoice PDF for an order. Shared by the account
# order page, the checkout confirmation page, and guest order tracking — each
# reaches a real, already-established form of access rather than trusting the
# order_number alone (which is visible in URLs/emails to anyone).
class InvoicesController < ApplicationController
  before_action -> { set_meta_tags noindex: true }

  def show
    @order = Order.find_by!(order_number: params[:order_number])

    unless order_accessible?(@order)
      redirect_to root_path, alert: "We couldn't find that order." and return
    end

    send_data InvoicePdf.new(@order).render,
      filename: "invoice-#{@order.order_number}.pdf",
      type: "application/pdf",
      disposition: "inline"
  end

  private

  def order_accessible?(order)
    return true if order.user_id.present? && order.user_id == current_user&.id
    return true if Array(session[:confirmable_order_ids]).include?(order.id)

    params[:email].present? && order.email_matches?(params[:email])
  end
end
