class SubscribersController < ApplicationController
  DOM_IDS = %w[newsletter_form_footer newsletter_form_home].freeze

  def create
    @subscriber = Subscriber.find_or_initialize_by(email: params[:email].to_s.strip.downcase)
    @subscriber.unsubscribed_at = nil
    @saved = @subscriber.save
    @dom_id = DOM_IDS.include?(params[:dom_id]) ? params[:dom_id] : "newsletter_form_footer"
    @theme = params[:theme] == "light" ? "light" : "dark"

    respond_to do |format|
      format.turbo_stream
      format.html do
        if @saved
          redirect_to root_path, notice: "Thanks — you're on the list."
        else
          redirect_to root_path, alert: "Please enter a valid email."
        end
      end
    end
  end
end
