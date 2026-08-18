require "rails_helper"

RSpec.describe "Admin::ProductQuestions", type: :request do
  before { sign_in create(:user, :admin) }

  it "lists product questions" do
    create(:product_question, question: "Is this true to size?")
    get admin_product_questions_path
    expect(response.body).to include("Is this true to size?")
  end

  it "filters unanswered vs answered" do
    unanswered = create(:product_question, question: "Unanswered one")
    answered = create(:product_question, question: "Answered one", answer: "Yes")

    get admin_product_questions_path(status: "unanswered")
    expect(response.body).to include("Unanswered one")
    expect(response.body).not_to include("Answered one")
  end

  it "answers a question and emails the asker" do
    question = create(:product_question)

    expect {
      patch admin_product_question_path(question), params: { answer: "Yes, true to size" }
    }.to have_enqueued_mail(ProductQuestionMailer, :answered)

    expect(question.reload.answer).to eq("Yes, true to size")
  end

  it "refuses to save a blank answer" do
    question = create(:product_question)
    patch admin_product_question_path(question), params: { answer: "" }
    expect(question.reload.answer).to be_nil
  end

  it "deletes a question" do
    question = create(:product_question)
    expect { delete admin_product_question_path(question) }.to change(ProductQuestion, :count).by(-1)
  end
end
