class OrderMailer < ApplicationMailer
  def confirmation(order)
    @order = order
    mail to: @order.email_for_receipt, subject: "Your order #{@order.order_number} is confirmed"
  end

  def shipped(order)
    @order = order
    mail to: @order.email_for_receipt, subject: "Your order #{@order.order_number} has shipped"
  end

  def payment_failed(order)
    @order = order
    mail to: @order.email_for_receipt, subject: "Payment failed for order #{@order.order_number}"
  end

  def return_request_updated(return_request)
    @return_request = return_request
    @order = return_request.order
    mail to: @order.email_for_receipt, subject: "Update on your return request for order #{@order.order_number}"
  end
end
