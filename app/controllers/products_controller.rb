class ProductsController < ApplicationController
  RECENTLY_VIEWED_MAX = 8

  def index
    base = Product.visible.includes(:category, :product_variants).with_attached_images
    @products = params[:q].present? ? base.search_by_text(params[:q]) : base.order(created_at: :desc)
    @products = @products.where(material: params[:material]) if params[:material].present?
    @products = @products.where("sale_price IS NOT NULL AND sale_price < base_price") if params[:sale].present?
    @products = @products.where("base_price >= ?", params[:min_price]) if params[:min_price].present?
    @products = @products.where("base_price <= ?", params[:max_price]) if params[:max_price].present?

    if params[:color].present?
      @products = @products.where(id: ProductVariant.active.where(color: params[:color]).select(:product_id))
    end
    @products = @products.where(id: ProductVariant.in_stock.select(:product_id)) if params[:in_stock].present?
    @products = @products.where("avg_rating >= ?", params[:min_rating]) if params[:min_rating].present?

    @products = @products.reorder(sort_order) if params[:sort].present?
    @products = @products.page(params[:page]).per(24)

    set_meta_tags title: index_meta_title

    render partial: "shared/product_grid", locals: { products: @products } if request.xhr?
  end

  def show
    @product = Product.visible.friendly.find(params[:id])
    @variants = @product.product_variants.active
    @reviews = @product.reviews.approved.includes(:user).order(created_at: :desc)
    @new_review = Review.new
    @can_review = user_signed_in? && current_user.verified_purchase_of(@product).present? &&
      !current_user.reviews.exists?(product_id: @product.id)
    @related_products = @product.category.products.visible.where.not(id: @product.id)
      .includes(:category).with_attached_images.limit(4)
    @product_questions = @product.product_questions.answered.order(answered_at: :desc)
    @new_product_question = ProductQuestion.new

    remember_recently_viewed(@product)

    set_meta_tags title: @product.meta_title.presence || @product.title,
      description: @product.meta_description.presence || @product.short_description.presence || @product.description.to_s.truncate(160),
      og: { title: @product.title, type: "product" }
  end

  # Renders a compact frame-only view (no layout) for the product card's
  # "Quick View" dialog — same variant data as the full page, condensed.
  def quick_view
    @product = Product.visible.friendly.find(params[:id])
    @variants = @product.product_variants.active
    render layout: false
  end

  private

  def sort_order
    case params[:sort]
    when "price_asc" then { base_price: :asc }
    when "price_desc" then { base_price: :desc }
    when "newest" then { created_at: :desc }
    else { created_at: :desc }
    end
  end

  def index_meta_title
    return "Results for “#{params[:q]}”" if params[:q].present?
    return "Sale" if params[:sale].present?
    "All Bedding"
  end

  def remember_recently_viewed(product)
    ids = recently_viewed_ids.reject { |id| id == product.id }.unshift(product.id).first(RECENTLY_VIEWED_MAX)
    cookies.signed[RECENTLY_VIEWED_COOKIE] = { value: ids, expires: 90.days }
  end
end
