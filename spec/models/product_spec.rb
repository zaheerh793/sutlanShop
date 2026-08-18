require "rails_helper"

RSpec.describe Product, type: :model do
  it "generates a friendly slug from the title" do
    product = create(:product, title: "Egyptian Cotton Sheet Set")
    expect(product.slug).to eq("egyptian-cotton-sheet-set")
  end

  describe "#effective_price" do
    it "returns the base price when there is no sale price" do
      product = build(:product, base_price: 79.00, sale_price: nil)
      expect(product.effective_price).to eq(79.00)
    end

    it "returns the sale price when present" do
      product = build(:product, base_price: 79.00, sale_price: 59.00)
      expect(product.effective_price).to eq(59.00)
    end

    it "prefers an active flash sale price over the regular sale price" do
      product = create(:product, base_price: 79.00, sale_price: 59.00)
      flash_sale = create(:flash_sale, starts_at: 1.hour.ago, ends_at: 1.hour.from_now)
      create(:flash_sale_item, flash_sale: flash_sale, product: product, flash_price: 39.00)

      expect(product.effective_price).to eq(39.00)
    end

    it "ignores a flash sale item belonging to an expired flash sale" do
      product = create(:product, base_price: 79.00, sale_price: 59.00)
      expired_sale = create(:flash_sale, starts_at: 2.days.ago, ends_at: 1.day.ago)
      create(:flash_sale_item, flash_sale: expired_sale, product: product, flash_price: 39.00)

      expect(product.effective_price).to eq(59.00)
    end
  end

  describe "#on_sale?" do
    it "is true when the sale price is lower than the base price" do
      product = build(:product, base_price: 79.00, sale_price: 59.00)
      expect(product).to be_on_sale
    end

    it "is false without a sale price" do
      product = build(:product, base_price: 79.00, sale_price: nil)
      expect(product).not_to be_on_sale
    end
  end

  describe "soft delete" do
    it "excludes discarded products from .visible" do
      product = create(:product, status: :published)
      product.discard
      expect(Product.visible).not_to include(product)
    end
  end

  describe "nested variants" do
    it "builds variants through accepts_nested_attributes_for" do
      product = build(:product)
      product.product_variants_attributes = [{ color: "White", sku: "V-1", stock_quantity: 5 }]
      product.save!
      expect(product.product_variants.reload.count).to eq(1)
    end
  end
end
