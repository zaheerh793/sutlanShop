class HomeController < ApplicationController
  PRICE_BANDS = [
    { label: "Under Rs. 3,000", max_price: 3000 },
    { label: "Rs. 3,000 – 6,000", min_price: 3000, max_price: 6000 },
    { label: "Rs. 6,000 – 10,000", min_price: 6000, max_price: 10000 },
    { label: "Rs. 10,000+", min_price: 10000 }
  ].freeze

  FAQS = [
    { q: "What's your return policy?", a: "Unused items in their original packaging can be returned within 30 days of delivery for a full refund." },
    { q: "How long does shipping take?", a: "Most orders arrive within 3–7 business days. Orders over Rs. 5,000 ship free." },
    { q: "How do I know what size to order?", a: "Check the size selector on each product page — sheet sets and fitted sheets list Twin through California King with exact dimensions in the specifications." },
    { q: "Is checkout secure?", a: "Yes — payment is processed through EasyPaisa or JazzCash's secure hosted checkout. We never store your payment details." },
    { q: "Can I track my order?", a: "Sign in and visit Account → Orders to see status and tracking as soon as it ships." }
  ].freeze

  def index
    set_meta_tags title: "Soft Linens, Honestly Made"

    @categories = nav_categories
    @flash_sale = FlashSale.current.first
    @flash_sale_items = @flash_sale ? live_flash_sale_items(@flash_sale) : []
    @best_sellers = best_sellers
    @trending = trending_products
    @new_arrivals = product_cards.order(created_at: :desc).limit(8)
    @on_sale = product_cards.where("sale_price IS NOT NULL AND sale_price < base_price").limit(8)
    @fabrics = Product.visible.distinct.pluck(:material).compact.sort
    @colors = ProductVariant.active.joins(:product).merge(Product.visible).distinct.pluck(:color, :color_hex).uniq(&:first)
    @price_bands = PRICE_BANDS
    @reviews = Review.approved.where.not(comment: [nil, ""]).includes(:user, :product, :order_item).order(created_at: :desc).limit(6)
    @overall_rating = Review.approved.average(:rating)&.round(1)
    @overall_reviews_count = Review.approved.count
    @product_count = Product.visible.count
    @fabric_products = product_cards.where.not(material: [nil, ""]).group_by(&:material).transform_values(&:first)
    @complementary_products = @best_sellers[1..3] || []
    @recently_viewed = recently_viewed_products
    @faqs = FAQS
    @hero_slides = HeroSlide.active.to_a.presence || [default_hero_slide]
  end

  private

  # Shown only when the admin hasn't configured any hero slides yet, so the
  # homepage never renders with an empty hero section.
  def default_hero_slide
    HeroSlide.new(
      eyebrow: "New season",
      headline: "Soft linens, honestly made.",
      subhead: "Breathable cotton, linen, and sateen bedding designed for a better night's sleep — without the markup.",
      cta_text: "Shop All Bedding",
      cta_url: products_path
    )
  end

  # Homepage renders many product cards across many sections — preload what
  # _product_card.html.erb touches (category, variants, images) to avoid N+1s.
  def product_cards
    Product.visible.includes(:category, :product_variants).with_attached_images
  end

  # Scoped to visible products only — a flash sale item pointing at a
  # discarded/unpublished product shouldn't surface (or link to a 404) on the homepage.
  def live_flash_sale_items(flash_sale)
    flash_sale.flash_sale_items
      .joins(:product).merge(Product.visible)
      .includes(product: [:category, :product_variants, { images_attachments: :blob }])
  end

  # Ranks by real sales first, then — since a young store may not have 8
  # products with a sales history yet — fills the rest of the row with
  # featured/newest products so the section never renders looking sparse.
  def best_sellers
    target = 8
    ranked_ids = OrderItem.joins(:order)
      .where(orders: { status: %w[paid processing shipped delivered] })
      .where.not(product_id: nil)
      .group(:product_id)
      .order(Arel.sql("SUM(order_items.quantity) DESC"))
      .limit(target)
      .sum(:quantity)
      .keys

    products = product_cards.where(id: ranked_ids).index_by(&:id)
    ranked = ranked_ids.map { |id| products[id] }.compact
    return ranked if ranked.size >= target

    remaining = target - ranked.size
    exclude_ids = ranked.map(&:id)
    filler = product_cards.where.not(id: exclude_ids).where(featured: true).order(created_at: :desc).limit(remaining).to_a
    if filler.size < remaining
      filler += product_cards.where.not(id: exclude_ids + filler.map(&:id))
        .order(created_at: :desc).limit(remaining - filler.size).to_a
    end

    ranked + filler
  end

  # Real last-7-day order velocity, distinct from best_sellers' all-time
  # ranking. Deliberately does NOT pad with featured/newest filler like
  # best_sellers does — if nothing has actually sold this week, the section
  # just doesn't render rather than dressing up unrelated products as "trending".
  def trending_products
    target = 8
    ranked_ids = OrderItem.joins(:order)
      .merge(Order.committed)
      .where(orders: { created_at: 7.days.ago.. })
      .where.not(product_id: nil)
      .group(:product_id)
      .order(Arel.sql("SUM(order_items.quantity) DESC"))
      .limit(target)
      .sum(:quantity)
      .keys
    return [] if ranked_ids.empty?

    products = product_cards.where(id: ranked_ids).index_by(&:id)
    ranked_ids.map { |id| products[id] }.compact
  end

  def recently_viewed_products
    ids = recently_viewed_ids
    return [] if ids.empty?

    products = product_cards.where(id: ids).index_by(&:id)
    ids.map { |id| products[id] }.compact
  end
end
