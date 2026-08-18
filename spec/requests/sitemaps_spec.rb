require "rails_helper"

RSpec.describe "Sitemaps", type: :request do
  describe "GET /sitemap.xml" do
    it "lists visible products and active categories" do
      category = create(:category)
      visible = create(:product, category: category, status: :published)
      draft = create(:product, category: category, status: :draft)

      get sitemap_path

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("application/xml")
      expect(response.body).to include(product_url(visible))
      expect(response.body).not_to include(product_url(draft))
      expect(response.body).to include(category_url(category))
    end
  end

  describe "GET /robots.txt" do
    it "references the sitemap and disallows private areas" do
      get "/robots.txt"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Sitemap: #{sitemap_url}")
      expect(response.body).to include("Disallow: /admin/")
      expect(response.body).to include("Disallow: /account/")
    end
  end
end
