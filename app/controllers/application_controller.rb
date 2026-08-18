class ApplicationController < ActionController::Base
  RECENTLY_VIEWED_COOKIE = :recently_viewed

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :configure_permitted_parameters, if: :devise_controller?

  helper_method :current_cart, :current_coupon, :nav_categories, :footer_spotlight_products

  protected

  # Lets links that send a signed-out visitor to sign in (e.g. the wishlist
  # button) carry a `return_to` param so they land back where they started
  # instead of the default post-login path.
  def after_sign_in_path_for(resource)
    stored_location_for(resource) || safe_return_to || super
  end

  # Only ever redirect to a same-app relative path — never follow an
  # attacker-supplied absolute/protocol-relative URL from this param.
  def safe_return_to
    return_to = params[:return_to]
    return_to if return_to.present? && return_to.start_with?("/") && !return_to.start_with?("//")
  end

  # Shared across header/footer nav on every page — cheap, small result set.
  # Only categories that actually have visible products, so nav/homepage never
  # show an empty-looking tile.
  def nav_categories
    @nav_categories ||= Category.active.top_level
      .joins(:products).merge(Product.visible).distinct
      .limit(8)
  end

  # Real product photos for the footer's mosaic — rendered on every page, so
  # kept to a tiny limited query with images preloaded (mirrors nav_categories above).
  def footer_spotlight_products
    @footer_spotlight_products ||= Product.visible.with_attached_images.order(created_at: :desc).limit(4)
  end

  def recently_viewed_ids
    (cookies.signed[RECENTLY_VIEWED_COOKIE] || []).map(&:to_i)
  end

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:first_name, :last_name, :phone])
    devise_parameter_sanitizer.permit(:account_update, keys: [:first_name, :last_name, :phone])
  end

  # Read-only lookup — does not create a cart just from browsing.
  def current_cart
    @current_cart ||= if user_signed_in?
      current_user.cart
    elsif session[:cart_token]
      Cart.find_by(session_id: session[:cart_token])
    end
  end

  # Coupon applied to this browser session, if any — validity (expiry, usage
  # limit, minimum subtotal) is checked separately via Coupon#usable? wherever
  # the discount actually gets applied or displayed.
  def current_coupon
    @current_coupon ||= session[:coupon_code].present? ? Coupon.active.find_by(code: session[:coupon_code]) : nil
  end

  # Finds or creates the cart to attach to — used when actually adding an item.
  def current_cart!
    @current_cart ||= if user_signed_in?
      current_user.cart || current_user.create_cart!
    else
      session[:cart_token] ||= SecureRandom.uuid
      Cart.find_or_create_by!(session_id: session[:cart_token])
    end
  end
end
