class WishlistItemsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_product, only: [:create, :destroy]

  def index
    @wishlist_items = current_user.wishlist_items
      .includes(product: [:category, :product_variants, { images_attachments: :blob }])
  end

  def create
    current_user.wishlist_items.find_or_create_by!(product: @product)

    respond_to do |format|
      format.html { redirect_back fallback_location: product_path(@product) }
      format.turbo_stream
    end
  end

  def destroy
    current_user.wishlist_items.find_by(product: @product)&.destroy

    respond_to do |format|
      format.html { redirect_back fallback_location: product_path(@product) }
      format.turbo_stream
    end
  end

  private

  def set_product
    @product = Product.friendly.find(params[:product_id])
  end
end
