require "rails_helper"

RSpec.describe Review, type: :model do
  it "requires a rating between 1 and 5" do
    expect(build(:review, rating: 0)).not_to be_valid
    expect(build(:review, rating: 6)).not_to be_valid
    expect(build(:review, rating: 3)).to be_valid
  end

  it "only allows one review per user per product" do
    product = create(:product)
    user = create(:user)
    create(:review, product: product, user: user)

    duplicate = build(:review, product: product, user: user)
    expect(duplicate).not_to be_valid
  end

  it "recalculates the product's rating and count after create" do
    product = create(:product)
    create(:review, product: product, rating: 4)
    create(:review, product: product, rating: 2)

    expect(product.reload.avg_rating).to eq(3.0)
    expect(product.reviews_count).to eq(2)
  end

  it "excludes unapproved reviews from the average" do
    product = create(:product)
    create(:review, product: product, rating: 5, approved: true)
    create(:review, product: product, rating: 1, approved: false)

    expect(product.reload.avg_rating).to eq(5.0)
    expect(product.reviews_count).to eq(1)
  end

  it "recalculates after destroy" do
    product = create(:product)
    review = create(:review, product: product, rating: 4)
    review.destroy

    expect(product.reload.avg_rating).to eq(0)
    expect(product.reviews_count).to eq(0)
  end
end
