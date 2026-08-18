require "rails_helper"

RSpec.describe "Admin::Dashboard", type: :request do
  context "when signed out" do
    it "redirects to sign in" do
      get admin_root_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "when signed in as a customer" do
    before { sign_in create(:user) }

    it "redirects to root with an alert" do
      get admin_root_path
      expect(response).to redirect_to(root_path)
      follow_redirect!
      expect(response.body).to include("not authorized")
    end
  end

  context "when signed in as an admin" do
    before { sign_in create(:user, :admin) }

    it "renders the dashboard" do
      get admin_root_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Dashboard")
    end
  end
end
