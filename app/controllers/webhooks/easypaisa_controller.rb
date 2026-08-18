module Webhooks
  # Handles EasyPaisa's postBackURL callback. EasyPaisa drives the customer's
  # browser through this endpoint in up to three stages:
  #   1. auth_token present        — must be forwarded to EasyPaisa's Confirm.jsf
  #   2. url present               — the authoritative stage: we fetch that URL
  #                                  server-to-server to get the real transaction
  #                                  status (never trust client-supplied success=true)
  #   3. orderRefNumber/success    — informational only. This stage is reachable
  #                                  directly by anyone (it's an unauthenticated
  #                                  GET/POST and the order number is visible in
  #                                  the checkout page source before payment), so
  #                                  its `success` flag is NEVER trusted to mark an
  #                                  order paid — only `failed` is honored from here.
  #                                  Only the server-verified `url` stage above can
  #                                  mark an order paid.
  class EasypaisaController < ApplicationController
    skip_before_action :verify_authenticity_token
    ALLOWED_HOSTS = %w[easypay.easypaisa.com.pk easypaystg.easypaisa.com.pk].freeze

    def callback
      if params[:auth_token].present?
        render_confirm_redirect
      elsif params[:url].present?
        verify_via_status_url
      elsif params[:orderRefNumber].present?
        handle_unverified_result
      else
        head :bad_request
      end
    end

    private

    # EasyPaisa requires this intermediate hop: forward the auth_token to their
    # Confirm.jsf endpoint (auto-submitted), which then redirects back here with
    # the final `url`/`orderRefNumber` params.
    def render_confirm_redirect
      @confirm_url = EasypaisaGateway.confirm_url
      @auth_token = params[:auth_token]
      @postback_url = webhooks_easypaisa_callback_url
      render :confirm_redirect
    end

    def verify_via_status_url
      uri = URI.parse(params[:url])

      unless uri.is_a?(URI::HTTPS) && ALLOWED_HOSTS.include?(uri.host)
        return head :forbidden
      end

      response = Net::HTTP.get_response(uri)
      data = JSON.parse(response.body)

      order = Order.find_by(order_number: data["order_id"])
      return head :not_found unless order
      return head :forbidden unless data["store_id"].to_s == EasypaisaGateway.store_id.to_s

      if data["transaction_status"].to_s.upcase == "PAID"
        order.mark_paid!(transaction_id: data["transaction_id"])
        clear_cart
      else
        order.mark_payment_failed!
      end

      redirect_to checkout_confirmation_path(order.order_number)
    rescue URI::InvalidURIError, JSON::ParserError
      head :bad_request
    end

    def handle_unverified_result
      order = Order.find_by(order_number: params[:orderRefNumber])
      return head :not_found unless order

      # success=true is client-supplied and unverified here — never trust it to
      # mark an order paid. Only the verify_via_status_url stage can do that.
      order.mark_payment_failed! unless params[:success].to_s == "true"

      redirect_to checkout_confirmation_path(order.order_number)
    end

    # The customer's own browser is what's redirected through this callback, so
    # their session (and therefore current_cart) is still available here.
    def clear_cart
      current_cart&.cart_items&.destroy_all
    end
  end
end
