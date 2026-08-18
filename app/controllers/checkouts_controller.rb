class CheckoutsController < ApplicationController
  FREE_SHIPPING_THRESHOLD = 5000.00
  FLAT_SHIPPING_RATE = 250.00

  before_action :require_cart_items, only: [:new, :create]
  before_action :ensure_stock_available, only: [:create]
  before_action -> { set_meta_tags noindex: true }

  def new
    @addresses = current_user ? current_user.addresses.order(default: :desc, created_at: :desc) : Address.none
    default_address = @addresses.find_by(default: true) || @addresses.first
    @address = default_address ? default_address.dup : Address.new(country: "PK")
    @selected_address_id = default_address&.id
  end

  def create
    if user_signed_in? && params[:address_id].present? && params[:address_id] != "new"
      @address = current_user.addresses.find(params[:address_id])
    else
      @address = Address.new(address_params.merge(address_type: :shipping, user: current_user))

      if @address.invalid?
        @addresses = current_user&.addresses || Address.none
        render :new, status: :unprocessable_entity and return
      end
    end

    if !user_signed_in? && params[:guest_email].blank?
      @address.errors.add(:base, "Email is required for guest checkout")
      @addresses = Address.none
      render :new, status: :unprocessable_entity and return
    end

    @address.save! unless @address.persisted?
    order = build_order(@address)
    remember_order_for_confirmation(order)

    if order.cash_on_delivery?
      order.place_cash_on_delivery!
      current_cart.cart_items.destroy_all
      redirect_to checkout_confirmation_path(order.order_number)
    else
      respond_with_gateway_form(order)
    end
  end

  def confirmation
    @order = Order.find_by!(order_number: params[:order_number])

    unless order_accessible?(@order)
      redirect_to root_path, alert: "We couldn't find that order." and return
    end
  end

  private

  # Guest checkouts have no account to scope by, so we also allow the order
  # through if it was created from this same browser session — but never by
  # order_number alone, since that's visible to anyone who can see the URL.
  def order_accessible?(order)
    return true if order.user_id.present? && order.user_id == current_user&.id

    Array(session[:confirmable_order_ids]).include?(order.id)
  end

  def remember_order_for_confirmation(order)
    session[:confirmable_order_ids] = (Array(session[:confirmable_order_ids]) + [order.id]).last(20)
  end

  def require_cart_items
    redirect_to cart_path, alert: "Your cart is empty." if current_cart.blank? || current_cart.cart_items.none?
  end

  # Stock can change between adding to cart and checking out (another sale,
  # an admin edit). Re-checking here — right before an order is created and
  # payment is attempted — closes most of that window; catching it after
  # payment would mean confirming a sale we can't fulfill.
  def ensure_stock_available
    unavailable = current_cart.cart_items.includes(:product_variant).select do |item|
      variant = item.product_variant
      variant.nil? || !variant.active? || item.quantity > variant.stock_quantity
    end

    return if unavailable.empty?

    unavailable.each do |item|
      variant = item.product_variant
      if variant.nil? || !variant.active? || variant.stock_quantity.zero?
        item.destroy
      else
        item.update!(quantity: variant.stock_quantity)
      end
    end

    redirect_to cart_path,
      alert: "Sorry, some items in your cart are no longer available in the quantity you selected — we've updated your cart, please review it."
  end

  def address_params
    params.require(:address).permit(:full_name, :line1, :line2, :city, :state, :postal_code, :country, :phone)
  end

  def payment_method_param
    case params[:payment_method]
    when "cash_on_delivery" then :cash_on_delivery
    when "jazzcash" then :jazzcash
    else :easypaisa
    end
  end

  def build_order(address)
    cart = current_cart
    subtotal = cart.subtotal
    shipping_amount = subtotal >= FREE_SHIPPING_THRESHOLD ? 0 : FLAT_SHIPPING_RATE
    coupon = current_coupon&.usable?(subtotal: subtotal) ? current_coupon : nil
    discount_amount = coupon&.discount_for(subtotal) || 0
    total_amount = subtotal + shipping_amount - discount_amount

    Order.transaction do
      order = Order.create!(
        user: current_user,
        guest_email: user_signed_in? ? nil : params[:guest_email],
        status: :pending,
        payment_status: :awaiting_payment,
        payment_method: payment_method_param,
        subtotal: subtotal,
        shipping_amount: shipping_amount,
        tax_amount: 0,
        discount_amount: discount_amount,
        coupon_code: coupon&.code,
        total_amount: total_amount,
        shipping_address: address,
        billing_address: address
      )

      cart.cart_items.includes(product_variant: :product).each do |cart_item|
        order.order_items.create!(OrderItem.build_from_cart_item(cart_item).attributes.except("id"))
      end

      session.delete(:coupon_code)

      order
    end
  end

  def respond_with_gateway_form(order)
    if order.jazzcash?
      @gateway_name = "JazzCash"
      @gateway_url = JazzcashGateway.checkout_url
      @form_fields = JazzcashGateway.new(order: order, return_url: webhooks_jazzcash_callback_url).form_fields
    else
      @gateway_name = "EasyPaisa"
      @gateway_url = EasypaisaGateway.checkout_url
      @form_fields = EasypaisaGateway.new(order: order, postback_url: webhooks_easypaisa_callback_url).form_fields
    end
    render :redirecting
  end
end
