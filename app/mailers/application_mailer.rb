class ApplicationMailer < ActionMailer::Base
  default from: "from@example.com"
  layout "mailer"

  # Mailer views don't auto-include ApplicationHelper in this Rails version —
  # without this, every mailer view calling `money` (order totals, cart
  # subtotals, etc.) raises NoMethodError the moment a background job actually
  # renders and sends it, which `have_enqueued_mail`-style specs never catch
  # since they only assert the mail was enqueued, not that it renders.
  helper :application
end
