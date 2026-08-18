module Admin
  class ReviewsController < Admin::BaseController
    before_action :set_review, only: [:update, :destroy]

    def index
      @reviews = Review.includes(:user, :product).order(created_at: :desc)
      @reviews = @reviews.where(approved: params[:approved] == "false" ? false : true) if params[:approved].present?
      @reviews = @reviews.page(params[:page])
    end

    def update
      @review.update!(approved: params[:approved] == "true")
      redirect_to admin_reviews_path, notice: "Review updated."
    end

    def destroy
      @review.destroy
      redirect_to admin_reviews_path, notice: "Review removed."
    end

    private

    def set_review
      @review = Review.find(params[:id])
    end
  end
end
