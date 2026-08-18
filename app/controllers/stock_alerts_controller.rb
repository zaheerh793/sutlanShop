class StockAlertsController < ApplicationController
  def create
    variant = ProductVariant.find(params[:product_variant_id])
    @stock_alert = variant.stock_alerts.find_or_initialize_by(email: params[:email].to_s.strip.downcase)
    @saved = @stock_alert.persisted? || @stock_alert.save

    respond_to do |format|
      format.turbo_stream
      format.html do
        if @saved
          redirect_to product_path(variant.product), notice: "We'll email you when it's back in stock."
        else
          redirect_to product_path(variant.product), alert: "Please enter a valid email."
        end
      end
    end
  end
end
