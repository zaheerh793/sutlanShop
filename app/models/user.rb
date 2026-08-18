class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum :role, { customer: 0, admin: 1 }

  has_one :cart, dependent: :destroy
  has_many :addresses, dependent: :destroy
  has_many :orders, dependent: :nullify
  has_many :reviews, dependent: :destroy
  has_many :wishlist_items, dependent: :destroy
  has_many :wishlisted_products, through: :wishlist_items, source: :product

  def wishlists?(product)
    wishlist_items.exists?(product_id: product.id)
  end

  def verified_purchase_of(product)
    order_items = OrderItem.joins(:order)
      .where(product_id: product.id, orders: { user_id: id, payment_status: :paid })
    order_items.first
  end

  def full_name
    [first_name, last_name].compact_blank.join(" ").presence || email
  end
end
