class ProductRequestsController < ApplicationController
  before_action -> { set_meta_tags noindex: true }

  def new
    @product_request = ProductRequest.new(product_name: params[:product_name])
  end

  def create
    @product_request = ProductRequest.new(product_request_params)

    if @product_request.save
      redirect_to new_product_request_path, notice: "Thanks — we'll look into it and email you if we add it."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def product_request_params
    params.require(:product_request).permit(:product_name, :details, :email)
  end
end
