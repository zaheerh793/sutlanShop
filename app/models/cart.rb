class Cart < ApplicationRecord
  belongs_to :user, optional: true
  has_many :cart_items, dependent: :destroy
  has_many :product_variants, through: :cart_items

  def total_quantity
    cart_items.sum(:quantity)
  end

  def subtotal
    cart_items.to_a.sum { |item| item.unit_price * item.quantity }
  end
end
