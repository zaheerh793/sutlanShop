require "rails_helper"

RSpec.describe "Webhooks::Easypaisa", type: :request do
  let(:order) { create(:order) }

  around do |example|
    original = ENV["EASYPAISA_STORE_ID"]
    ENV["EASYPAISA_STORE_ID"] = "12345"
    example.run
    ENV["EASYPAISA_STORE_ID"] = original
  end

  describe "auth_token stage" do
    it "renders an auto-submitting form to EasyPaisa's Confirm.jsf" do
      get webhooks_easypaisa_callback_path, params: { auth_token: "abc123" }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Confirm.jsf")
      expect(response.body).to include("abc123")
    end
  end

  describe "url verification stage" do
    def stub_status(body)
      fake_response = instance_double(Net::HTTPResponse, body: body.to_json)
      allow(Net::HTTP).to receive(:get_response).and_return(fake_response)
    end

    it "marks the order paid when EasyPaisa confirms PAID" do
      stub_status(
        transaction_status: "PAID", store_id: "12345", order_id: order.order_number,
        transaction_id: "TXN-1", transaction_amount: order.total_amount.to_s, payment_method: "MA"
      )

      get webhooks_easypaisa_callback_path, params: { url: "https://easypay.easypaisa.com.pk/status/1" }

      expect(order.reload).to be_payment_paid
      expect(order.easypaisa_transaction_id).to eq("TXN-1")
      expect(response).to redirect_to(checkout_confirmation_path(order.order_number))
    end

    it "marks the order failed when EasyPaisa reports a non-PAID status" do
      stub_status(transaction_status: "FAILED", store_id: "12345", order_id: order.order_number)

      get webhooks_easypaisa_callback_path, params: { url: "https://easypay.easypaisa.com.pk/status/1" }

      expect(order.reload).to be_payment_failed
    end

    it "rejects a status url that isn't on an EasyPaisa host" do
      get webhooks_easypaisa_callback_path, params: { url: "https://evil.example.com/status/1" }
      expect(response).to have_http_status(:forbidden)
    end

    it "rejects a mismatched store id" do
      stub_status(transaction_status: "PAID", store_id: "99999", order_id: order.order_number)
      get webhooks_easypaisa_callback_path, params: { url: "https://easypay.easypaisa.com.pk/status/1" }

      expect(response).to have_http_status(:forbidden)
      expect(order.reload).to be_payment_awaiting_payment
    end
  end

  describe "unverified fallback stage" do
    it "does not mark the order paid on a client-supplied success=true (unverified — could be spoofed)" do
      get webhooks_easypaisa_callback_path, params: { orderRefNumber: order.order_number, success: "true", transactionId: "TXN-2" }
      expect(order.reload).not_to be_payment_paid
      expect(order.reload).to be_payment_awaiting_payment
    end

    it "marks the order failed on success=false" do
      get webhooks_easypaisa_callback_path, params: { orderRefNumber: order.order_number, success: "false" }
      expect(order.reload).to be_payment_failed
    end
  end
end
