class CartItemsController < ApplicationController
  before_action :set_cart_item, only: [:update, :destroy]

  def create
    variant = ProductVariant.active.find(params[:product_variant_id])

    unless variant.in_stock?
      redirect_to product_path(variant.product), alert: "Sorry, that item just sold out." and return
    end

    quantity_to_add = params.fetch(:quantity, 1).to_i

    @cart = current_cart!
    item = @cart.cart_items.find_or_initialize_by(product_variant: variant)
    base_quantity = item.persisted? ? item.quantity : 0

    item.unit_price = variant.price
    item.quantity = [base_quantity + quantity_to_add, variant.stock_quantity].min
    item.save!

    load_cart_items

    respond_to do |format|
      format.html { redirect_to cart_path, notice: "Added to cart." }
      format.turbo_stream
    end
  end

  def update
    quantity = params[:quantity].to_i
    stock = @cart_item.product_variant.stock_quantity

    if quantity <= 0 || stock <= 0
      @cart_item.destroy
    else
      @cart_item.update!(quantity: [quantity, stock].min)
    end

    @cart = current_cart
    load_cart_items

    respond_to do |format|
      format.html { redirect_to cart_path }
      format.turbo_stream
    end
  end

  def destroy
    @cart_item.destroy

    @cart = current_cart
    load_cart_items

    respond_to do |format|
      format.html { redirect_to cart_path, notice: "Removed from cart." }
      format.turbo_stream { flash.now[:notice] = "Removed from cart." }
    end
  end

  private

  def set_cart_item
    @cart_item = current_cart.cart_items.find(params[:id])
  end

  def load_cart_items
    @cart_items = @cart ? @cart.cart_items.includes(product_variant: :product) : []
  end
end
