class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product, optional: true
  belongs_to :product_variant, optional: true

  validates :product_title, :unit_price, :total, presence: true

  def self.build_from_cart_item(cart_item)
    new(
      product: cart_item.product,
      product_variant: cart_item.product_variant,
      product_title: cart_item.product.title,
      variant_description: cart_item.product_variant.label,
      sku: cart_item.product_variant.sku,
      unit_price: cart_item.unit_price,
      quantity: cart_item.quantity,
      total: cart_item.line_total
    )
  end
end
