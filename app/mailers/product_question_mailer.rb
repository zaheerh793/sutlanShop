class ProductQuestionMailer < ApplicationMailer
  def answered(product_question)
    @product_question = product_question
    @product = product_question.product
    mail to: @product_question.asker_email, subject: "Your question about #{@product.title} has been answered"
  end
end
