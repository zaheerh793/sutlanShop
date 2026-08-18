module Admin
  class ProductQuestionsController < Admin::BaseController
    before_action :set_product_question, only: [:update, :destroy]

    def index
      @product_questions = ProductQuestion.includes(:product, :user).order(created_at: :desc)
      @product_questions = case params[:status]
      when "unanswered" then @product_questions.unanswered
      when "answered" then @product_questions.answered
      else @product_questions
      end
      @product_questions = @product_questions.page(params[:page])
    end

    def update
      if params[:answer].blank?
        redirect_to admin_product_questions_path, alert: "Write an answer before submitting."
      else
        @product_question.answer!(params[:answer])
        redirect_to admin_product_questions_path, notice: "Answer sent."
      end
    end

    def destroy
      @product_question.destroy
      redirect_to admin_product_questions_path, notice: "Question removed."
    end

    private

    def set_product_question
      @product_question = ProductQuestion.find(params[:id])
    end
  end
end
