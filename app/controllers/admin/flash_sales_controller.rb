module Admin
  class FlashSalesController < Admin::BaseController
    before_action :set_flash_sale, only: [:edit, :update, :destroy]

    def index
      @flash_sales = FlashSale.order(starts_at: :desc)
    end

    def new
      @flash_sale = FlashSale.new(starts_at: Time.current, ends_at: 1.day.from_now, active: true)
      @flash_sale.flash_sale_items.build
    end

    def create
      @flash_sale = FlashSale.new(flash_sale_params)
      if @flash_sale.save
        redirect_to admin_flash_sales_path, notice: "Flash sale created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      @flash_sale.flash_sale_items.build if @flash_sale.flash_sale_items.empty?
    end

    def update
      if @flash_sale.update(flash_sale_params)
        redirect_to admin_flash_sales_path, notice: "Flash sale updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @flash_sale.destroy
      redirect_to admin_flash_sales_path, notice: "Flash sale deleted."
    end

    private

    def set_flash_sale
      @flash_sale = FlashSale.find(params[:id])
    end

    def flash_sale_params
      params.require(:flash_sale).permit(:name, :starts_at, :ends_at, :active,
        flash_sale_items_attributes: [:id, :product_id, :flash_price, :_destroy])
    end
  end
end
