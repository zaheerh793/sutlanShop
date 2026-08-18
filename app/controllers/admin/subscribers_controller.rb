module Admin
  class SubscribersController < Admin::BaseController
    def index
      @subscribers = Subscriber.order(created_at: :desc).page(params[:page])
    end
  end
end
