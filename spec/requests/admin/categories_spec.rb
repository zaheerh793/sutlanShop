require "rails_helper"

RSpec.describe "Admin::Categories", type: :request do
  before { sign_in create(:user, :admin) }

  describe "POST /admin/categories" do
    it "creates a category" do
      expect {
        post admin_categories_path, params: { category: { name: "Duvet Covers", active: true } }
      }.to change(Category, :count).by(1)

      expect(response).to redirect_to(admin_categories_path)
    end
  end

  describe "DELETE /admin/categories/:id" do
    it "removes a category with no products" do
      category = create(:category)
      expect { delete admin_category_path(category) }.to change(Category, :count).by(-1)
    end

    it "refuses to remove a category with products" do
      category = create(:category)
      create(:product, category: category)
      expect { delete admin_category_path(category) }.not_to change(Category, :count)
    end
  end
end
