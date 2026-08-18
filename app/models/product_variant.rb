class ProductVariant < ApplicationRecord
  belongs_to :product
  has_one_attached :swatch_image
  has_many :cart_items, dependent: :destroy
  has_many :stock_alerts, dependent: :destroy

  enum :size, { twin: 0, twin_xl: 1, full: 2, queen: 3, king: 4, california_king: 5 }, allow_nil: true

  validates :color, :sku, presence: true
  validates :stock_quantity, numericality: { greater_than_or_equal_to: 0 }

  scope :active, -> { where(active: true) }
  scope :in_stock, -> { active.where("stock_quantity > 0") }

  after_update :notify_stock_alerts, if: :back_in_stock?

  def price
    price_override.presence || product.effective_price
  end

  def in_stock?
    active? && stock_quantity.positive?
  end

  def label
    [size&.titleize, color].compact.join(" / ")
  end

  private

  def back_in_stock?
    saved_change_to_stock_quantity? && stock_quantity_before_last_save.to_i <= 0 && stock_quantity.positive?
  end

  def notify_stock_alerts
    stock_alerts.pending.find_each do |alert|
      StockAlertMailer.back_in_stock(alert).deliver_later
      alert.update_column(:notified_at, Time.current)
    end
  end
end
