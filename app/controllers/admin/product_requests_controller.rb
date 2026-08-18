module Admin
  class ProductRequestsController < Admin::BaseController
    before_action :set_product_request, only: [:update, :destroy]

    def index
      @product_requests = ProductRequest.order(created_at: :desc)
      @product_requests = @product_requests.where(status: params[:status]) if params[:status].present?
      @product_requests = @product_requests.page(params[:page])
    end

    def update
      @product_request.update!(status: params[:status])
      redirect_to admin_product_requests_path, notice: "Request updated."
    end

    def destroy
      @product_request.destroy
      redirect_to admin_product_requests_path, notice: "Request removed."
    end

    private

    def set_product_request
      @product_request = ProductRequest.find(params[:id])
    end
  end
end
