module Users
  class RegistrationsController < Devise::RegistrationsController
    def create
      guest_session_id = session[:cart_token]
      super do |user|
        CartMergeService.new(user: user, guest_session_id: guest_session_id).call if user.persisted?
      end
    end
  end
end
