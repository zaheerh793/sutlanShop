require "rails_helper"

RSpec.describe "ProductQuestions", type: :request do
  let(:product) { create(:product) }

  describe "POST /products/:product_id/product_questions" do
    it "lets a guest ask a question with an email" do
      expect {
        post product_product_questions_path(product), params: { product_question: { question: "Is this true to size?", email: "shopper@example.com" } }
      }.to change(ProductQuestion, :count).by(1)

      expect(response).to redirect_to(product_path(product))
      expect(ProductQuestion.last.email).to eq("shopper@example.com")
    end

    it "lets a signed-in user ask without an email" do
      user = create(:user)
      sign_in user

      expect {
        post product_product_questions_path(product), params: { product_question: { question: "Is this true to size?" } }
      }.to change(ProductQuestion, :count).by(1)

      expect(ProductQuestion.last.user).to eq(user)
    end

    it "rejects a guest question without an email" do
      expect {
        post product_product_questions_path(product), params: { product_question: { question: "Is this true to size?" } }
      }.not_to change(ProductQuestion, :count)
    end
  end
end
