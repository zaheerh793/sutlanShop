require "rails_helper"

RSpec.describe ProductQuestion, type: :model do
  let(:product) { create(:product) }

  it "requires a question" do
    expect(build(:product_question, product: product, question: "")).not_to be_valid
  end

  it "requires an email when there's no signed-in user" do
    expect(build(:product_question, product: product, email: "")).not_to be_valid
  end

  it "doesn't require an email when asked by a signed-in user" do
    question = build(:product_question, product: product, email: "", user: create(:user))
    expect(question).to be_valid
  end

  describe "scopes" do
    it "separates answered from unanswered" do
      answered = create(:product_question, product: product, answer: "Yes, true to size")
      unanswered = create(:product_question, product: product, answer: nil)

      expect(ProductQuestion.answered).to contain_exactly(answered)
      expect(ProductQuestion.unanswered).to contain_exactly(unanswered)
    end
  end

  describe "#answer!" do
    it "sets the answer and emails the asker" do
      question = create(:product_question, product: product)

      expect { question.answer! "Yes, true to size" }
        .to have_enqueued_mail(ProductQuestionMailer, :answered).with(question)

      expect(question.reload.answer).to eq("Yes, true to size")
      expect(question.answered_at).to be_present
    end
  end
end
