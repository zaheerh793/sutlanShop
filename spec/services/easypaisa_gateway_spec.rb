require "rails_helper"

RSpec.describe EasypaisaGateway do
  let(:address) { create(:address) }
  let(:order) { create(:order, shipping_address: address, billing_address: address, total_amount: 129.50, guest_email: "shopper@example.com") }

  around do |example|
    original_store_id = ENV["EASYPAISA_STORE_ID"]
    original_hash_key = ENV["EASYPAISA_HASH_KEY"]
    original_mode = ENV["EASYPAISA_MODE"]
    ENV["EASYPAISA_STORE_ID"] = "12345"
    ENV["EASYPAISA_HASH_KEY"] = "0123456789abcdef"
    ENV["EASYPAISA_MODE"] = "sandbox"
    example.run
    ENV["EASYPAISA_STORE_ID"] = original_store_id
    ENV["EASYPAISA_HASH_KEY"] = original_hash_key
    ENV["EASYPAISA_MODE"] = original_mode
  end

  describe ".checkout_url" do
    it "uses the sandbox host by default" do
      expect(described_class.checkout_url).to eq("https://easypaystg.easypaisa.com.pk/easypay/Index.jsf")
    end

    it "uses the production host in production mode" do
      ENV["EASYPAISA_MODE"] = "production"
      expect(described_class.checkout_url).to eq("https://easypay.easypaisa.com.pk/easypay/Index.jsf")
    end
  end

  describe "#form_fields" do
    it "raises without credentials configured" do
      ENV["EASYPAISA_STORE_ID"] = ""
      gateway = described_class.new(order: order, postback_url: "https://example.com/webhooks/easypaisa")
      expect { gateway.form_fields }.to raise_error(EasypaisaGateway::ConfigurationError)
    end

    it "includes the store id, order number, and formatted amount" do
      gateway = described_class.new(order: order, postback_url: "https://example.com/webhooks/easypaisa")
      fields = gateway.form_fields

      expect(fields["storeId"]).to eq("12345")
      expect(fields["orderRefNum"]).to eq(order.order_number)
      expect(fields["amount"]).to eq("129.5")
      expect(fields["emailAddr"]).to eq("shopper@example.com")
      expect(fields["postBackURL"]).to eq("https://example.com/webhooks/easypaisa")
    end

    it "produces a hash that decrypts back to the exact signed fields" do
      gateway = described_class.new(order: order, postback_url: "https://example.com/webhooks/easypaisa")
      fields = gateway.form_fields

      cipher = OpenSSL::Cipher.new("aes-128-ecb")
      cipher.decrypt
      cipher.key = "0123456789abcdef"
      decrypted = cipher.update(Base64.strict_decode64(fields["merchantHashedReq"])) + cipher.final

      expect(decrypted).to eq(
        "amount=129.5&autoRedirect=1&emailAddr=shopper@example.com&" \
        "expiryDate=#{fields["expiryDate"]}&orderRefNum=#{order.order_number}&" \
        "postBackURL=https://example.com/webhooks/easypaisa&storeId=12345"
      )
    end
  end
end
