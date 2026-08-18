require "rails_helper"

RSpec.describe "Home", type: :request do
  describe "GET /" do
    it "renders a live flash sale with its products" do
      product = create(:product, title: "Cloudsoft Duvet Cover", base_price: 100.00, status: :published)
      flash_sale = create(:flash_sale, name: "Weekend Blowout", starts_at: 1.hour.ago, ends_at: 1.hour.from_now)
      create(:flash_sale_item, flash_sale: flash_sale, product: product, flash_price: 65.00)

      get root_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Weekend Blowout")
      expect(response.body).to include("Cloudsoft Duvet Cover")
    end

    it "does not render a flash sale section when none is active" do
      get root_path

      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("Flash Sale")
    end

    it "does not render an expired flash sale" do
      expired = create(:flash_sale, name: "Old Sale", starts_at: 2.days.ago, ends_at: 1.day.ago)
      create(:flash_sale_item, flash_sale: expired)

      get root_path

      expect(response.body).not_to include("Old Sale")
    end
  end
end
