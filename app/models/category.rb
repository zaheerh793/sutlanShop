class Category < ApplicationRecord
  extend FriendlyId
  friendly_id :name, use: :slugged

  has_one_attached :image do |attachable|
    attachable.variant :micro, resize_to_fill: [120, 120]
    attachable.variant :thumb, resize_to_fill: [500, 500]
  end

  belongs_to :parent, class_name: "Category", optional: true
  has_many :subcategories, class_name: "Category", foreign_key: :parent_id, dependent: :nullify
  has_many :products, dependent: :restrict_with_error

  validates :name, presence: true
  validates :image, content_type: ["image/png", "image/jpeg", "image/webp"], size: { less_than: 5.megabytes }

  scope :active, -> { where(active: true) }
  scope :top_level, -> { where(parent_id: nil) }
  default_scope { order(:position, :name) }

  def should_generate_new_friendly_id?
    name_changed? || super
  end
end
