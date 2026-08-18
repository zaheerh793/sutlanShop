class FlashSaleItem < ApplicationRecord
  belongs_to :flash_sale
  belongs_to :product

  validates :flash_price, presence: true, numericality: { greater_than: 0 }
  validates :product_id, uniqueness: { scope: :flash_sale_id }
  validate :flash_price_below_base_price

  def discount_percent
    return 0 if product.base_price.to_f.zero?

    (((product.base_price - flash_price) / product.base_price) * 100).round
  end

  private

  def flash_price_below_base_price
    return if flash_price.blank? || product.nil? || product.base_price.blank?

    errors.add(:flash_price, "must be less than the product's regular price") if flash_price >= product.base_price
  end
end
