require "rails_helper"

RSpec.describe "Admin::Products", type: :request do
  let(:category) { create(:category) }

  before { sign_in create(:user, :admin) }

  describe "POST /admin/products" do
    it "creates a product with a nested variant" do
      expect {
        post admin_products_path, params: {
          product: {
            title: "Linen Duvet Cover",
            category_id: category.id,
            sku: "LDC-001",
            base_price: "89.00",
            material: "Linen",
            product_type: "duvet_cover",
            status: "published",
            product_variants_attributes: {
              "0" => { color: "Sage", sku: "LDC-001-0", stock_quantity: "12" }
            }
          }
        }
      }.to change(Product, :count).by(1).and change(ProductVariant, :count).by(1)

      expect(response).to redirect_to(admin_products_path)
    end

    it "re-renders the form when invalid" do
      post admin_products_path, params: { product: { title: "", category_id: category.id } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "DELETE /admin/products/:id" do
    it "discards instead of destroying" do
      product = create(:product, category: category)
      expect { delete admin_product_path(product) }.not_to change(Product.with_discarded, :count)
      expect(product.reload).to be_discarded
    end
  end
end
