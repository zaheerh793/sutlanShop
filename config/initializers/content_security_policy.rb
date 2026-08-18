# Be sure to restart your server when you modify this file.

Rails.application.configure do
  config.content_security_policy do |policy|
    policy.default_src :self
    policy.font_src    :self, :https, :data, "fonts.gstatic.com"
    policy.img_src     :self, :https, :data
    policy.object_src  :none
    policy.base_uri    :self
    policy.script_src  :self, :https
    # Inline style="" attributes (e.g. dynamic gradients/transforms) are used throughout
    # the storefront — CSP nonces don't cover the style attribute, so :unsafe_inline is
    # the only realistic option here without rewriting every dynamic style to a CSS class.
    policy.style_src   :self, :https, :unsafe_inline, "fonts.googleapis.com"
    policy.connect_src :self, :https
  end

  # Generate per-request nonces for the handful of first-party inline <script> tags
  # (theme pre-paint script, payment-gateway auto-submit redirects) — see
  # javascript_tag(nonce: true) call sites. Deliberately NOT session-id-based (the
  # Rails guide's own example): request.session.id is blank until something writes to
  # the session, which is true on literally every visitor's first page load — that
  # left the theme pre-paint script (present on every page) broken on first visit.
  # A fresh random nonce per request avoids that and is the more correct CSP practice
  # anyway (nonces are meant to be single-use, not reused across a whole session).
  config.content_security_policy_nonce_generator = ->(request) { SecureRandom.base64(16) }
  config.content_security_policy_nonce_directives = %w[script-src]

  config.content_security_policy_report_only = false
end
