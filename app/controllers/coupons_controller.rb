class CouponsController < ApplicationController
  def create
    coupon = Coupon.active.find_by(code: params[:code].to_s.strip.upcase)
    subtotal = current_cart&.subtotal || 0

    if coupon&.usable?(subtotal: subtotal)
      session[:coupon_code] = coupon.code
      flash.now[:notice] = "Coupon applied."
    else
      flash.now[:alert] = "That coupon code isn't valid."
    end

    render_cart
  end

  def destroy
    session.delete(:coupon_code)
    render_cart
  end

  private

  def render_cart
    @cart = current_cart
    @cart_items = @cart ? @cart.cart_items.includes(product_variant: :product) : []

    respond_to do |format|
      format.html { redirect_to cart_path }
      format.turbo_stream { render partial: "cart_items/update_streams" }
    end
  end
end
