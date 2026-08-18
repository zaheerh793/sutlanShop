class Product < ApplicationRecord
  extend FriendlyId
  friendly_id :title, use: :slugged
  include PgSearch::Model
  include Discard::Model

  belongs_to :category
  has_many :product_variants, dependent: :destroy
  has_many :reviews, dependent: :destroy
  has_many :product_questions, dependent: :destroy
  has_many :wishlist_items, dependent: :destroy
  has_many :flash_sale_items, dependent: :destroy
  has_many :flash_sales, through: :flash_sale_items
  has_many_attached :images do |attachable|
    attachable.variant :micro, resize_to_fill: [120, 120]
    attachable.variant :thumb, resize_to_fill: [500, 500]
  end

  accepts_nested_attributes_for :product_variants, allow_destroy: true,
    reject_if: proc { |attrs| attrs["color"].blank? && attrs["sku"].blank? }

  enum :product_type, {
    flat_sheet: 0, fitted_sheet: 1, sheet_set: 2, pillowcase: 3,
    duvet_cover: 4, comforter: 5, mattress_protector: 6, pillow_sham: 7,
    bedspread: 8
  }
  enum :status, { draft: 0, published: 1, archived: 2 }

  validates :title, :sku, :base_price, presence: true
  validates :images, content_type: ["image/png", "image/jpeg", "image/webp"], size: { less_than: 5.megabytes }

  pg_search_scope :search_by_text,
    against: [:title, :description, :material],
    using: { tsearch: { prefix: true } }

  scope :visible, -> { kept.published }

  # Checked ahead of the regular sale_price since a flash sale is meant to be
  # the deeper, time-boxed discount. Only called from single-product contexts
  # (product page, quick view, add-to-cart) — never loop over this in a
  # product listing, it issues a query per call.
  def effective_price
    active_flash_price || sale_price.presence || base_price
  end

  def on_sale?
    sale_price.present? && sale_price < base_price
  end

  # In-memory over product_variants so callers that preload the association
  # (every product listing view) don't trigger a query per card.
  def in_stock?
    product_variants.any? { |v| v.active? && v.in_stock? }
  end

  def sold_out?
    product_variants.any?(&:active?) && !in_stock?
  end

  def should_generate_new_friendly_id?
    title_changed? || super
  end

  private

  def active_flash_price
    flash_sale_items.joins(:flash_sale).merge(FlashSale.current).pick(:flash_price)
  end
end
