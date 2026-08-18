module Admin
  class ReturnRequestsController < Admin::BaseController
    ALLOWED_TRANSITIONS = %w[approved rejected completed].freeze

    before_action :set_return_request, only: [:update]

    def index
      @return_requests = ReturnRequest.includes(order: :user).order(created_at: :desc)
      @return_requests = @return_requests.where(status: params[:status]) if params[:status].present?
      @return_requests = @return_requests.page(params[:page])
    end

    def update
      if ALLOWED_TRANSITIONS.include?(params[:status])
        @return_request.public_send("#{params[:status]}!")
        redirect_to admin_return_requests_path, notice: "Return request updated."
      else
        redirect_to admin_return_requests_path, alert: "Invalid status."
      end
    end

    private

    def set_return_request
      @return_request = ReturnRequest.find(params[:id])
    end
  end
end
