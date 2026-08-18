require "rails_helper"

RSpec.describe "Categories", type: :request do
  describe "GET /categories" do
    it "lists active top-level categories" do
      visible = create(:category, active: true)
      hidden = create(:category, active: false)

      get categories_path

      expect(response.body).to include(visible.name)
      expect(response.body).not_to include(hidden.name)
    end

    it "shows the correct visible product count per category" do
      category_a = create(:category, active: true)
      category_b = create(:category, active: true)
      create_list(:product, 2, category: category_a, status: :published)
      create(:product, category: category_a, status: :draft)
      create(:product, category: category_b, status: :published)

      get categories_path

      expect(response.body).to include("2 items")
      expect(response.body).to include("1 item")
    end
  end

  describe "GET /categories/:id" do
    let(:category) { create(:category) }

    # Scoped to the results grid — the header's mega-menu shows a handful of
    # "top products" per category on every page, so an unscoped
    # whole-page check can false-positive on a product that's correctly
    # excluded from the filtered results but happens to appear in nav chrome.
    def products_grid
      Nokogiri::HTML5.parse(response.body).at_css("#products_grid")&.to_html || ""
    end

    it "lists published products in the category" do
      product = create(:product, category: category, status: :published)

      get category_path(category)

      expect(products_grid).to include(product.title)
    end

    it "filters by material" do
      cotton = create(:product, category: category, material: "Cotton", status: :published)
      linen = create(:product, category: category, material: "Linen", status: :published)

      get category_path(category, material: "Cotton")

      expect(products_grid).to include(cotton.title)
      expect(products_grid).not_to include(linen.title)
    end

    it "filters by price range" do
      cheap = create(:product, category: category, base_price: 20, status: :published)
      pricey = create(:product, category: category, base_price: 200, status: :published)

      get category_path(category, min_price: 100)

      expect(products_grid).to include(pricey.title)
      expect(products_grid).not_to include(cheap.title)
    end
  end
end
