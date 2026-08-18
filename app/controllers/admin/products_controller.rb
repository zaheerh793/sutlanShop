module Admin
  class ProductsController < Admin::BaseController
    before_action :set_product, only: [:edit, :update, :destroy]

    def index
      @products = Product.kept.includes(:category).order(created_at: :desc).page(params[:page])
    end

    def new
      @product = Product.new
      @product.product_variants.build
    end

    def create
      @product = Product.new(product_params)
      if @product.save
        redirect_to admin_products_path, notice: "Product created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @product.update(product_params)
        redirect_to admin_products_path, notice: "Product updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @product.discard
      redirect_to admin_products_path, notice: "Product archived."
    end

    private

    def set_product
      @product = Product.friendly.find(params[:id])
    end

    def product_params
      params.require(:product).permit(
        :title, :description, :short_description, :category_id, :sku,
        :base_price, :sale_price, :material, :thread_count, :product_type,
        :status, :featured, :meta_title, :meta_description,
        images: [],
        product_variants_attributes: [:id, :size, :color, :color_hex, :sku, :price_override, :stock_quantity, :active, :_destroy]
      )
    end
  end
end
