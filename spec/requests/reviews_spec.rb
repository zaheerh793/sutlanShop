require "rails_helper"

RSpec.describe "Reviews", type: :request do
  let(:product) { create(:product) }
  let(:user) { create(:user) }

  describe "POST /products/:product_id/reviews" do
    it "blocks review submission without a verified purchase" do
      sign_in user
      expect {
        post product_reviews_path(product), params: { review: { rating: 5, comment: "Great!" } }
      }.not_to change(Review, :count)

      expect(response).to redirect_to(product_path(product))
    end

    it "allows a review from a customer with a paid order for the product" do
      order = create(:order, user: user)
      variant = create(:product_variant, product: product)
      create(:order_item, order: order, product: product, product_variant: variant)
      order.mark_paid!(transaction_id: "TXN-1")

      sign_in user

      expect {
        post product_reviews_path(product), params: { review: { rating: 5, title: "Great", comment: "Loved it" } }
      }.to change(Review, :count).by(1)

      review = Review.last
      expect(review).to be_verified_purchase
      expect(response).to redirect_to(product_path(product))
    end
  end

  describe "DELETE /reviews/:id" do
    it "lets a user remove their own review" do
      review = create(:review, product: product, user: user)
      sign_in user

      expect { delete review_path(review) }.to change(Review, :count).by(-1)
    end
  end
end
