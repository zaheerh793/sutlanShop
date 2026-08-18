# Folds a guest's session-keyed cart into their account cart right after they
# sign in or register, so items added while browsing anonymously aren't lost.
class CartMergeService
  def initialize(user:, guest_session_id:)
    @user = user
    @guest_session_id = guest_session_id
  end

  def call
    return if @guest_session_id.blank?

    guest_cart = Cart.find_by(session_id: @guest_session_id, user_id: nil)
    return unless guest_cart

    user_cart = @user.cart || @user.create_cart!

    guest_cart.cart_items.includes(:product_variant).each do |guest_item|
      next unless guest_item.product_variant.stock_quantity.positive?

      existing_item = user_cart.cart_items.find_by(product_variant_id: guest_item.product_variant_id)

      if existing_item
        merged_quantity = existing_item.quantity + guest_item.quantity
        existing_item.update!(quantity: [merged_quantity, guest_item.product_variant.stock_quantity].min)
      else
        guest_item.update!(cart: user_cart)
      end
    end

    guest_cart.destroy
  end
end
