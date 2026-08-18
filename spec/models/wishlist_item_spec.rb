require "rails_helper"

RSpec.describe WishlistItem, type: :model do
  it "only allows one wishlist entry per user per product" do
    product = create(:product)
    user = create(:user)
    create(:wishlist_item, user: user, product: product)

    duplicate = build(:wishlist_item, user: user, product: product)
    expect(duplicate).not_to be_valid
  end
end
