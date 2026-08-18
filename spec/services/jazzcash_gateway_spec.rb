require "rails_helper"

RSpec.describe JazzcashGateway do
  let(:address) { create(:address) }
  let(:order) { create(:order, shipping_address: address, billing_address: address, total_amount: 129.50, guest_email: "shopper@example.com") }

  around do |example|
    original_merchant_id = ENV["JAZZCASH_MERCHANT_ID"]
    original_password = ENV["JAZZCASH_PASSWORD"]
    original_salt = ENV["JAZZCASH_INTEGRITY_SALT"]
    original_mode = ENV["JAZZCASH_MODE"]
    ENV["JAZZCASH_MERCHANT_ID"] = "MC12345"
    ENV["JAZZCASH_PASSWORD"] = "abc12345"
    ENV["JAZZCASH_INTEGRITY_SALT"] = "0123456789abcdef"
    ENV["JAZZCASH_MODE"] = "sandbox"
    example.run
    ENV["JAZZCASH_MERCHANT_ID"] = original_merchant_id
    ENV["JAZZCASH_PASSWORD"] = original_password
    ENV["JAZZCASH_INTEGRITY_SALT"] = original_salt
    ENV["JAZZCASH_MODE"] = original_mode
  end

  describe ".checkout_url" do
    it "uses the sandbox host by default" do
      expect(described_class.checkout_url).to eq("https://sandbox.jazzcash.com.pk/CustomerPortal/transactionmanagement/merchantform/")
    end

    it "uses the production host in production mode" do
      ENV["JAZZCASH_MODE"] = "production"
      expect(described_class.checkout_url).to eq("https://payments.jazzcash.com.pk/CustomerPortal/transactionmanagement/merchantform/")
    end
  end

  describe "#form_fields" do
    it "raises without credentials configured" do
      ENV["JAZZCASH_MERCHANT_ID"] = ""
      gateway = described_class.new(order: order, return_url: "https://example.com/webhooks/jazzcash")
      expect { gateway.form_fields }.to raise_error(JazzcashGateway::ConfigurationError)
    end

    it "includes the merchant id, order number, and amount in paisa" do
      gateway = described_class.new(order: order, return_url: "https://example.com/webhooks/jazzcash")
      fields = gateway.form_fields

      expect(fields["pp_MerchantID"]).to eq("MC12345")
      expect(fields["pp_TxnRefNo"]).to eq(order.order_number)
      expect(fields["pp_Amount"]).to eq("12950")
      expect(fields["pp_ReturnURL"]).to eq("https://example.com/webhooks/jazzcash")
      expect(fields["pp_SecureHash"]).to be_present
    end
  end

  describe ".verify" do
    it "accepts a secure hash it itself computed" do
      gateway = described_class.new(order: order, return_url: "https://example.com/webhooks/jazzcash")
      fields = gateway.form_fields

      expect(described_class.verify(fields)).to be true
    end

    it "rejects a tampered response code" do
      gateway = described_class.new(order: order, return_url: "https://example.com/webhooks/jazzcash")
      fields = gateway.form_fields.merge("pp_ResponseCode" => "000")

      expect(described_class.verify(fields)).to be false
    end

    it "rejects a missing secure hash" do
      expect(described_class.verify({ "pp_TxnRefNo" => order.order_number })).to be false
    end
  end
end
