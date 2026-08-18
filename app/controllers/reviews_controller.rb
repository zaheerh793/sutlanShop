class ReviewsController < ApplicationController
  before_action :authenticate_user!

  def create
    product = Product.friendly.find(params[:product_id])
    order_item = current_user.verified_purchase_of(product)

    if order_item.nil?
      redirect_to product_path(product), alert: "You can only review products you've purchased." and return
    end

    review = product.reviews.build(review_params.merge(user: current_user, order_item: order_item, verified_purchase: true))

    if review.save
      redirect_to product_path(product), notice: "Thanks for your review!"
    else
      redirect_to product_path(product), alert: review.errors.full_messages.to_sentence
    end
  end

  def destroy
    review = current_user.reviews.find(params[:id])
    product = review.product
    review.destroy
    redirect_to product_path(product), notice: "Review removed."
  end

  private

  def review_params
    params.require(:review).permit(:rating, :title, :comment)
  end
end
