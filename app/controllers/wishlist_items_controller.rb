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
      format.html { redirect_back fallback_location: product_path(@product), notice: "Added to wishlist." }
      format.turbo_stream { flash.now[:notice] = "Added to wishlist." }
    end
  end

  def destroy
    current_user.wishlist_items.find_by(product: @product)&.destroy

    respond_to do |format|
      format.html { redirect_back fallback_location: product_path(@product), notice: "Removed from wishlist." }
      format.turbo_stream { flash.now[:notice] = "Removed from wishlist." }
    end
  end

  private

  def set_product
    @product = Product.friendly.find(params[:product_id])
  end
end
