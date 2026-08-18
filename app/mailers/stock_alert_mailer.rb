class StockAlertMailer < ApplicationMailer
  def back_in_stock(stock_alert)
    @stock_alert = stock_alert
    @variant = stock_alert.product_variant
    @product = @variant.product
    mail to: @stock_alert.email, subject: "#{@product.title} is back in stock"
  end
end
