module Users
  class SessionsController < Devise::SessionsController
    def create
      guest_session_id = session[:cart_token]
      super do |user|
        CartMergeService.new(user: user, guest_session_id: guest_session_id).call
      end
    end
  end
end
