require "rails_helper"

RSpec.describe FlashSaleItem, type: :model do
  it "requires a positive flash price" do
    expect(build(:flash_sale_item, flash_price: nil)).not_to be_valid
    expect(build(:flash_sale_item, flash_price: 0)).not_to be_valid
  end

  it "requires the flash price to be below the product's regular price" do
    product = create(:product, base_price: 50.00)
    item = build(:flash_sale_item, product: product, flash_price: 50.00)

    expect(item).not_to be_valid
    expect(item.errors[:flash_price]).to be_present
  end

  it "only allows a product to appear once per flash sale" do
    flash_sale = create(:flash_sale)
    product = create(:product)
    create(:flash_sale_item, flash_sale: flash_sale, product: product)

    duplicate = build(:flash_sale_item, flash_sale: flash_sale, product: product)
    expect(duplicate).not_to be_valid
  end

  describe "#discount_percent" do
    it "computes the percentage off the regular price" do
      product = create(:product, base_price: 100.00)
      item = create(:flash_sale_item, product: product, flash_price: 75.00)

      expect(item.discount_percent).to eq(25)
    end
  end
end
