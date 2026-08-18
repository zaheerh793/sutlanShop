class FlashSale < ApplicationRecord
  has_many :flash_sale_items, dependent: :destroy
  has_many :products, through: :flash_sale_items

  accepts_nested_attributes_for :flash_sale_items, allow_destroy: true,
    reject_if: proc { |attrs| attrs["product_id"].blank? }

  validates :name, :starts_at, :ends_at, presence: true
  validate :ends_after_starts

  scope :active, -> { where(active: true) }
  scope :current, -> { active.where("starts_at <= ? AND ends_at > ?", Time.current, Time.current) }

  def live?
    active? && starts_at <= Time.current && ends_at > Time.current
  end

  private

  def ends_after_starts
    return if starts_at.blank? || ends_at.blank?

    errors.add(:ends_at, "must be after the start time") if ends_at <= starts_at
  end
end
