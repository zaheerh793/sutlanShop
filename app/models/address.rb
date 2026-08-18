class Address < ApplicationRecord
  belongs_to :user, optional: true

  enum :address_type, { shipping: 0, billing: 1 }

  validates :full_name, :line1, :city, :postal_code, :country, :phone, presence: true

  before_save :ensure_single_default, if: :default?
  before_save :default_when_first_for_user, unless: :default?

  def to_lines
    [full_name, line1, line2, [city, state, postal_code].compact_blank.join(", "), country].compact_blank
  end

  private

  def ensure_single_default
    return unless user_id

    user.addresses.where.not(id: id).update_all(default: false)
  end

  def default_when_first_for_user
    return unless user_id

    self.default = true unless user.addresses.where.not(id: id).exists?
  end
end
