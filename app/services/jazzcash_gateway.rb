# Integrates JazzCash's "Mobile Wallet / Pay Now" hosted checkout (HTTPPost
# transaction) — the redirect-based flow documented in JazzCash's merchant
# integration guide. There is no official Ruby gem for this, so the request
# signing and redirect construction are implemented directly against those
# mechanics: an HMAC-SHA256 "Secure Hash" (keyed with the merchant's Integrity
# Salt) over the alphabetically-sorted, non-empty `pp_`-prefixed fields, POSTed
# to a hosted checkout page.
#
# Reference endpoints (unchanged across the community integrations this was
# verified against): sandbox host sandbox.jazzcash.com.pk, production host
# payments.jazzcash.com.pk, both exposing
# /CustomerPortal/transactionmanagement/merchantform/ (checkout) and returning
# the customer to pp_ReturnURL with the transaction result — see
# Webhooks::JazzcashController.
#
# Verify field names against your own merchant sandbox credentials before
# going live; JazzCash does not publish a machine-readable API spec.
class JazzcashGateway
  SANDBOX_BASE_URL = "https://sandbox.jazzcash.com.pk/CustomerPortal/transactionmanagement/merchantform/".freeze
  PRODUCTION_BASE_URL = "https://payments.jazzcash.com.pk/CustomerPortal/transactionmanagement/merchantform/".freeze

  class ConfigurationError < StandardError; end

  class << self
    def checkout_url
      sandbox? ? SANDBOX_BASE_URL : PRODUCTION_BASE_URL
    end

    def sandbox?
      ENV.fetch("JAZZCASH_MODE", "sandbox") != "production"
    end

    def merchant_id
      ENV.fetch("JAZZCASH_MERCHANT_ID", "")
    end

    def password
      ENV.fetch("JAZZCASH_PASSWORD", "")
    end

    def integrity_salt
      ENV.fetch("JAZZCASH_INTEGRITY_SALT", "")
    end

    # Recomputes the Secure Hash over the pp_ fields JazzCash sent back
    # (excluding pp_SecureHash itself) and compares it to the one they sent,
    # so the callback can verify the response wasn't tampered with before
    # trusting pp_ResponseCode. Used by Webhooks::JazzcashController.
    def verify(returned_params)
      given_hash = returned_params["pp_SecureHash"]
      return false if given_hash.blank?

      fields = returned_params.to_h.select { |k, _| k.to_s.start_with?("pp_") }.except("pp_SecureHash")
      ActiveSupport::SecurityUtils.secure_compare(compute_secure_hash(fields), given_hash)
    end

    def compute_secure_hash(fields)
      sorted = fields.sort.to_h.reject { |_, v| v.blank? }
      message = "#{integrity_salt}&#{sorted.map { |k, v| "#{k}=#{v}" }.join('&')}"
      OpenSSL::HMAC.hexdigest("sha256", integrity_salt, message)
    end
  end

  def initialize(order:, return_url:)
    @order = order
    @return_url = return_url
  end

  # Hidden fields for the auto-submitting form POSTed to JazzcashGateway.checkout_url.
  def form_fields
    if self.class.merchant_id.blank? || self.class.password.blank? || self.class.integrity_salt.blank?
      raise ConfigurationError, "JAZZCASH_MERCHANT_ID/JAZZCASH_PASSWORD/JAZZCASH_INTEGRITY_SALT are not configured"
    end

    base_fields.merge("pp_SecureHash" => secure_hash(base_fields))
  end

  private

  def base_fields
    @base_fields ||= {
      "pp_Version" => "1.1",
      "pp_TxnType" => "MWALLET",
      "pp_Language" => "EN",
      "pp_MerchantID" => self.class.merchant_id,
      "pp_Password" => self.class.password,
      "pp_TxnRefNo" => @order.order_number,
      "pp_Amount" => formatted_amount,
      "pp_TxnCurrency" => "PKR",
      "pp_TxnDateTime" => txn_datetime,
      "pp_BillReference" => @order.order_number,
      "pp_Description" => "Order #{@order.order_number}",
      "pp_TxnExpiryDateTime" => expiry_datetime,
      "pp_ReturnURL" => @return_url
    }
  end

  # JazzCash expects the amount in the minor unit (paisa) with no decimal point.
  def formatted_amount
    @formatted_amount ||= (@order.total_amount * 100).to_i.to_s
  end

  def txn_datetime
    @txn_datetime ||= Time.current.in_time_zone("Asia/Karachi").strftime("%Y%m%d%H%M%S")
  end

  def expiry_datetime
    @expiry_datetime ||= 1.day.from_now.in_time_zone("Asia/Karachi").strftime("%Y%m%d%H%M%S")
  end

  def secure_hash(fields)
    self.class.compute_secure_hash(fields)
  end
end
