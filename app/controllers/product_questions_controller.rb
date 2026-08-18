class ProductQuestionsController < ApplicationController
  def create
    product = Product.friendly.find(params[:product_id])
    question = product.product_questions.build(product_question_params)
    question.user = current_user if user_signed_in?

    if question.save
      redirect_to product_path(product), notice: "Thanks — we'll email you as soon as it's answered."
    else
      redirect_to product_path(product), alert: question.errors.full_messages.to_sentence
    end
  end

  private

  def product_question_params
    params.require(:product_question).permit(:question, :email)
  end
end
