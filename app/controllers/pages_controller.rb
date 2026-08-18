class PagesController < ApplicationController
  LAST_UPDATED = Date.new(2026, 8, 5)

  before_action -> { @last_updated = LAST_UPDATED }

  def privacy
    set_meta_tags title: "Privacy Policy"
  end

  def terms
    set_meta_tags title: "Terms of Service"
  end

  def shipping_policy
    set_meta_tags title: "Shipping Policy"
  end

  def returns_policy
    set_meta_tags title: "Returns & Refund Policy"
  end
end
