class CartsController < ApplicationController
  before_action -> { set_meta_tags noindex: true, title: "Your Cart" }

  def show
    @cart = current_cart
    @cart_items = @cart ? @cart.cart_items.includes(product_variant: :product) : []
    @cross_sell = cross_sell_products
  end

  private

  def cross_sell_products
    cart_product_ids = @cart_items.map { |item| item.product.id }
    category_ids = @cart_items.map { |item| item.product.category_id }.uniq

    scope = Product.visible.includes(:category, :product_variants).with_attached_images
    scope = category_ids.any? ? scope.where(category_id: category_ids) : scope
    scope.where.not(id: cart_product_ids).order(created_at: :desc).limit(4)
  end
end
