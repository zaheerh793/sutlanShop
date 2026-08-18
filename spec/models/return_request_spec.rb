require "rails_helper"

RSpec.describe ReturnRequest, type: :model do
  let(:order) { create(:order, status: :delivered, delivered_at: 5.days.ago) }

  it "is invalid without a reason" do
    return_request = build(:return_request, order: order, reason: "")
    expect(return_request).not_to be_valid
  end

  it "only allows one return request per order" do
    create(:return_request, order: order)
    duplicate = build(:return_request, order: order)
    expect(duplicate).not_to be_valid
  end

  describe "#approve!" do
    it "marks it approved and emails the customer" do
      return_request = create(:return_request, order: order)
      expect { return_request.approve! }.to have_enqueued_mail(OrderMailer, :return_request_updated).with(return_request)
      expect(return_request.reload).to be_approved
    end
  end

  describe "#reject!" do
    it "marks it rejected and emails the customer" do
      return_request = create(:return_request, order: order)
      expect { return_request.reject! }.to have_enqueued_mail(OrderMailer, :return_request_updated).with(return_request)
      expect(return_request.reload).to be_rejected
    end
  end

  describe "#complete!" do
    it "marks it completed and emails the customer" do
      return_request = create(:return_request, order: order, status: :approved)
      expect { return_request.complete! }.to have_enqueued_mail(OrderMailer, :return_request_updated).with(return_request)
      expect(return_request.reload).to be_completed
    end
  end
end
