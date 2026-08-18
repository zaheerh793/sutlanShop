require "rails_helper"

RSpec.describe "Webhooks::Jazzcash", type: :request do
  let(:order) { create(:order, payment_method: :jazzcash) }

  around do |example|
    original_salt = ENV["JAZZCASH_INTEGRITY_SALT"]
    ENV["JAZZCASH_INTEGRITY_SALT"] = "0123456789abcdef"
    example.run
    ENV["JAZZCASH_INTEGRITY_SALT"] = original_salt
  end

  def signed_params(fields)
    fields.merge("pp_SecureHash" => JazzcashGateway.compute_secure_hash(fields))
  end

  it "marks the order paid on a verified success response" do
    params = signed_params("pp_TxnRefNo" => order.order_number, "pp_ResponseCode" => "000", "pp_RetreivalReferenceNo" => "RRN-1")

    post webhooks_jazzcash_callback_path, params: params

    expect(order.reload).to be_payment_paid
    expect(order.jazzcash_transaction_id).to eq("RRN-1")
    expect(response).to redirect_to(checkout_confirmation_path(order.order_number))
  end

  it "marks the order failed on a verified non-success response" do
    params = signed_params("pp_TxnRefNo" => order.order_number, "pp_ResponseCode" => "121")

    post webhooks_jazzcash_callback_path, params: params

    expect(order.reload).to be_payment_failed
  end

  it "does not mark the order paid when the secure hash doesn't verify (could be spoofed)" do
    params = { "pp_TxnRefNo" => order.order_number, "pp_ResponseCode" => "000", "pp_SecureHash" => "not-a-real-hash" }

    post webhooks_jazzcash_callback_path, params: params

    expect(order.reload).not_to be_payment_paid
    expect(order.reload).to be_payment_failed
  end

  it "404s for an unknown order" do
    params = signed_params("pp_TxnRefNo" => "ORD-DOESNOTEXIST", "pp_ResponseCode" => "000")

    post webhooks_jazzcash_callback_path, params: params

    expect(response).to have_http_status(:not_found)
  end
end
