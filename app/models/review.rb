class Review < ApplicationRecord
  belongs_to :product
  belongs_to :user
  belongs_to :order_item, optional: true

  validates :rating, presence: true, inclusion: { in: 1..5 }
  validates :user_id, uniqueness: { scope: :product_id, message: "have already reviewed this product" }

  scope :approved, -> { where(approved: true) }

  after_commit :recalculate_product_rating, on: [:create, :update, :destroy]

  private

  def recalculate_product_rating
    approved_reviews = product.reviews.approved
    product.update_columns(
      avg_rating: approved_reviews.average(:rating)&.round(2) || 0,
      reviews_count: approved_reviews.count
    )
  end
end
