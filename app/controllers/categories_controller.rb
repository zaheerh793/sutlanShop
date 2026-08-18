class CategoriesController < ApplicationController
  def index
    set_meta_tags title: "Shop by Category"
    @categories = Category.active.top_level
    @product_counts = Product.visible.where(category_id: @categories.map(&:id)).group(:category_id).count
  end

  def show
    @category = Category.active.friendly.find(params[:id])
    @products = filtered_products.page(params[:page]).per(24)
    set_meta_tags title: @category.name, description: @category.description
    set_meta_tags og: { image: helpers.rails_blob_url(@category.image) } if @category.image.attached?

    render partial: "shared/product_grid", locals: { products: @products } if request.xhr?
  end

  private

  def filtered_products
    products = Product.visible.where(category: category_and_subcategories)
      .includes(:category, :product_variants).with_attached_images
    products = products.where(material: params[:material]) if params[:material].present?
    products = products.where(base_price: price_range) if params[:min_price].present? || params[:max_price].present?
    if params[:color].present?
      products = products.where(id: ProductVariant.active.where(color: params[:color]).select(:product_id))
    end
    products = products.where(id: ProductVariant.in_stock.select(:product_id)) if params[:in_stock].present?
    products = products.where("avg_rating >= ?", params[:min_rating]) if params[:min_rating].present?
    products.order(created_at: :desc)
  end

  def category_and_subcategories
    [@category.id] + @category.subcategories.pluck(:id)
  end

  def price_range
    (params[:min_price].presence || 0).to_f..(params[:max_price].presence || Float::INFINITY).to_f
  end
end
