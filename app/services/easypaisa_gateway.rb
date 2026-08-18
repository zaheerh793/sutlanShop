# Integrates EasyPaisa's "EasyPay OpenAPI" hosted checkout (the redirect-based flow
# used across the Pakistani market in place of Stripe). There is no official Ruby
# gem for this, so the request signing and redirect construction are implemented
# directly against the mechanics documented in EasyPaisa's merchant integration
# guide ("Open API without RSA"): an AES-128-ECB encrypted, base64-encoded request
# hash, POSTed to a hosted checkout page.
#
# Reference endpoints (unchanged across the community integrations this was
# verified against): sandbox host easypaystg.easypaisa.com.pk, production host
# easypay.easypaisa.com.pk, both exposing /easypay/Index.jsf (checkout) and
# /easypay/Confirm.jsf (auth_token confirmation step — see Webhooks::EasypaisaController).
#
# Verify field names against your own merchant sandbox credentials before going
# live; EasyPaisa does not publish a machine-readable API spec.
class EasypaisaGateway
  SANDBOX_BASE_URL = "https://easypaystg.easypaisa.com.pk/easypay".freeze
  PRODUCTION_BASE_URL = "https://easypay.easypaisa.com.pk/easypay".freeze

  class ConfigurationError < StandardError; end

  class << self
    def checkout_url
      "#{base_url}/Index.jsf"
    end

    def confirm_url
      "#{base_url}/Confirm.jsf"
    end

    def base_url
      sandbox? ? SANDBOX_BASE_URL : PRODUCTION_BASE_URL
    end

    def sandbox?
      ENV.fetch("EASYPAISA_MODE", "sandbox") != "production"
    end

    def store_id
      ENV.fetch("EASYPAISA_STORE_ID", "")
    end

    def hash_key
      ENV.fetch("EASYPAISA_HASH_KEY", "")
    end
  end

  def initialize(order:, postback_url:)
    @order = order
    @postback_url = postback_url
  end

  # Hidden fields for the auto-submitting form POSTed to EasypaisaGateway.checkout_url.
  def form_fields
    raise ConfigurationError, "EASYPAISA_STORE_ID/EASYPAISA_HASH_KEY are not configured" if self.class.store_id.blank? || self.class.hash_key.blank?

    {
      "storeId" => self.class.store_id,
      "orderRefNum" => @order.order_number,
      "expiryDate" => expiry_date,
      "amount" => formatted_amount,
      "emailAddr" => @order.email_for_receipt,
      "autoRedirect" => "1",
      "postBackURL" => @postback_url,
      "merchantHashedReq" => hashed_request
    }
  end

  private

  def formatted_amount
    @formatted_amount ||= format("%.1f", @order.total_amount)
  end

  def expiry_date
    @expiry_date ||= 10.days.from_now.in_time_zone("Asia/Karachi").strftime("%Y%m%d %H%M%S")
  end

  # AES-128-ECB with PKCS#7 padding (applied automatically by OpenSSL), key = merchant
  # hash key, plaintext = "&"-joined key=value pairs in alphabetical key order.
  def hashed_request
    params = {
      "amount" => formatted_amount,
      "autoRedirect" => "1",
      "emailAddr" => @order.email_for_receipt,
      "expiryDate" => expiry_date,
      "orderRefNum" => @order.order_number,
      "postBackURL" => @postback_url,
      "storeId" => self.class.store_id
    }
    plaintext = params.map { |key, value| "#{key}=#{value}" }.join("&")

    cipher = OpenSSL::Cipher.new("aes-128-ecb")
    cipher.encrypt
    cipher.key = self.class.hash_key
    encrypted = cipher.update(plaintext) + cipher.final
    Base64.strict_encode64(encrypted)
  end
end
