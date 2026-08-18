class HeroSlide < ApplicationRecord
  has_one_attached :image do |attachable|
    attachable.variant :micro, resize_to_fill: [160, 90]
  end

  validates :headline, :cta_text, :cta_url, presence: true
  validates :image, content_type: ["image/png", "image/jpeg", "image/webp"], size: { less_than: 5.megabytes }

  scope :active, -> { where(active: true) }
  default_scope { order(:position, :created_at) }
end
