module Account
  class AddressesController < Account::BaseController
    before_action :set_address, only: [:edit, :update, :destroy]

    def index
      @addresses = current_user.addresses.order(default: :desc, created_at: :desc)
    end

    def new
      @address = current_user.addresses.build
    end

    def create
      @address = current_user.addresses.build(address_params)
      if @address.save
        redirect_to account_addresses_path, notice: "Address added."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @address.update(address_params)
        redirect_to account_addresses_path, notice: "Address updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @address.destroy
      redirect_to account_addresses_path, notice: "Address removed."
    end

    private

    def set_address
      @address = current_user.addresses.find(params[:id])
    end

    def address_params
      params.require(:address).permit(:address_type, :full_name, :line1, :line2, :city, :state, :postal_code, :country, :phone, :default)
    end
  end
end
