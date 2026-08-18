module Account
  class BaseController < ApplicationController
    before_action :authenticate_user!
    before_action -> { set_meta_tags noindex: true }
  end
end
