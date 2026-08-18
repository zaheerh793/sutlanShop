module Webhooks
  # Handles JazzCash's pp_ReturnURL callback. The customer's browser is
  # redirected here (via a POST from JazzCash's hosted checkout) with the
  # transaction result. The pp_SecureHash is recomputed and compared
  # server-side before pp_ResponseCode is ever trusted — a client could
  # otherwise POST a forged "000" (success) response directly at this
  # unauthenticated endpoint.
  class JazzcashController < ApplicationController
    skip_before_action :verify_authenticity_token

    SUCCESS_CODE = "000".freeze

    def callback
      order = Order.find_by(order_number: params[:pp_TxnRefNo])
      return head :not_found unless order

      if JazzcashGateway.verify(params.to_unsafe_h)
        if params[:pp_ResponseCode] == SUCCESS_CODE
          order.mark_paid!(transaction_id: params[:pp_RetreivalReferenceNo].presence || params[:pp_TxnRefNo])
          clear_cart
        else
          order.mark_payment_failed!
        end
      else
        order.mark_payment_failed!
      end

      redirect_to checkout_confirmation_path(order.order_number)
    end

    private

    # The customer's own browser is what's redirected through this callback, so
    # their session (and therefore current_cart) is still available here.
    def clear_cart
      current_cart&.cart_items&.destroy_all
    end
  end
end
