class CartMailer < ApplicationMailer
  def abandoned(cart)
    @cart = cart
    @cart_items = cart.cart_items.includes(product_variant: :product)
    mail to: cart.user.email, subject: "You left something in your cart"
  end
end
