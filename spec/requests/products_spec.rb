require "rails_helper"

RSpec.describe "Products", type: :request do
  let(:category) { create(:category) }

  # Scoped to the results grid only — the header's mega-menu renders a handful
  # of "top products" per category on every page, so a whole-page
  # `response.body.include?(title)` check can false-positive on a product
  # that's excluded from the actual filtered results but happens to show up
  # in unrelated nav chrome.
  def products_grid
    Nokogiri::HTML5.parse(response.body).at_css("#products_grid")&.to_html || ""
  end

  describe "GET /products" do
    it "lists visible products" do
      published = create(:product, category: category, status: :published)
      draft = create(:product, category: category, status: :draft)

      get products_path

      expect(products_grid).to include(published.title)
      expect(products_grid).not_to include(draft.title)
    end

    it "filters by search query" do
      create(:product, category: category, title: "Egyptian Cotton Sheet Set", status: :published)
      create(:product, category: category, title: "Linen Duvet Cover", status: :published)

      get products_path(q: "cotton")

      expect(products_grid).to include("Egyptian Cotton Sheet Set")
      expect(products_grid).not_to include("Linen Duvet Cover")
    end

    it "offers a product request link when a search has no results" do
      get products_path(q: "nonexistent-item-xyz")

      expect(response.body).to include("No products found")
      expect(response.body).to include(new_product_request_path)
    end

    it "filters by material" do
      cotton = create(:product, category: category, material: "Cotton", status: :published)
      linen = create(:product, category: category, material: "Linen", status: :published)

      get products_path(material: "Cotton")

      expect(products_grid).to include(cotton.title)
      expect(products_grid).not_to include(linen.title)
    end

    it "filters to items on sale" do
      on_sale = create(:product, category: category, base_price: 100, sale_price: 80, status: :published)
      full_price = create(:product, category: category, base_price: 100, sale_price: nil, status: :published)

      get products_path(sale: "true")

      expect(products_grid).to include(on_sale.title)
      expect(products_grid).not_to include(full_price.title)
    end

    it "filters by price range" do
      cheap = create(:product, category: category, base_price: 20, status: :published)
      pricey = create(:product, category: category, base_price: 200, status: :published)

      get products_path(min_price: 100)

      expect(products_grid).to include(pricey.title)
      expect(products_grid).not_to include(cheap.title)

      get products_path(max_price: 50)

      expect(products_grid).to include(cheap.title)
      expect(products_grid).not_to include(pricey.title)
    end

    it "filters by color" do
      sage_product = create(:product, category: category, status: :published)
      create(:product_variant, product: sage_product, color: "Sage")
      white_product = create(:product, category: category, status: :published)
      create(:product_variant, product: white_product, color: "White")

      get products_path(color: "Sage")

      expect(products_grid).to include(sage_product.title)
      expect(products_grid).not_to include(white_product.title)
    end

    it "filters to in-stock items only" do
      in_stock = create(:product, category: category, status: :published)
      create(:product_variant, product: in_stock, stock_quantity: 5, active: true)
      sold_out = create(:product, category: category, status: :published)
      create(:product_variant, product: sold_out, stock_quantity: 0, active: true)

      get products_path(in_stock: "true")

      expect(products_grid).to include(in_stock.title)
      expect(products_grid).not_to include(sold_out.title)
    end

    it "filters by minimum rating" do
      top_rated = create(:product, category: category, status: :published, avg_rating: 4.5)
      low_rated = create(:product, category: category, status: :published, avg_rating: 2.0)

      get products_path(min_rating: 4)

      expect(products_grid).to include(top_rated.title)
      expect(products_grid).not_to include(low_rated.title)
    end

    it "sorts by price ascending and descending" do
      cheap = create(:product, category: category, base_price: 20, status: :published)
      pricey = create(:product, category: category, base_price: 200, status: :published)

      get products_path(sort: "price_asc")
      expect(products_grid.index(cheap.title)).to be < products_grid.index(pricey.title)

      get products_path(sort: "price_desc")
      expect(products_grid.index(pricey.title)).to be < products_grid.index(cheap.title)
    end
  end

  describe "GET /products/:id" do
    it "shows a published product with its variants" do
      product = create(:product, category: category, status: :published)
      variant = create(:product_variant, product: product)

      get product_path(product)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(product.title)
      expect(response.body).to include(variant.color)
    end

    it "404s for a draft product" do
      product = create(:product, category: category, status: :draft)
      get product_path(product)
      expect(response).to have_http_status(:not_found)
    end

    it "uses the admin-provided meta title and description when present" do
      product = create(:product, category: category, status: :published,
        meta_title: "Custom SEO Title", meta_description: "Custom SEO description.")

      get product_path(product)

      expect(response.body).to include("Custom SEO Title")
      expect(response.body).to include('content="Custom SEO description."')
    end

    it "falls back to the product title/description when no meta fields are set" do
      product = create(:product, category: category, status: :published, meta_title: nil, meta_description: nil,
        short_description: "Fallback description.")

      get product_path(product)

      expect(response.body).to include('content="Fallback description."')
    end

    it "renders the rating breakdown when the product has approved reviews" do
      product = create(:product, category: category, status: :published)
      create(:review, product: product, rating: 5)
      create(:review, product: product, rating: 3)

      get product_path(product)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("2 reviews")
    end
  end
end
