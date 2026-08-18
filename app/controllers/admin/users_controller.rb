module Admin
  class UsersController < Admin::BaseController
    before_action :set_user, only: [:show, :update]

    def index
      @users = User.order(created_at: :desc)
      @users = @users.where("email ILIKE ?", "%#{params[:q]}%") if params[:q].present?
      @users = @users.page(params[:page])
    end

    def show
      @orders = @user.orders.order(created_at: :desc)
    end

    def update
      if @user == current_user && params[:role] != "admin"
        redirect_to admin_user_path(@user), alert: "You can't remove your own admin access." and return
      end

      @user.update!(role: params[:role])
      redirect_to admin_user_path(@user), notice: "Role updated."
    end

    private

    def set_user
      @user = User.find(params[:id])
    end
  end
end
