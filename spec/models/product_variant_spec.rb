require "rails_helper"

RSpec.describe ProductVariant, type: :model do
  describe "#price" do
    it "falls back to the product's effective price" do
      product = create(:product, base_price: 79.00, sale_price: 59.00)
      variant = create(:product_variant, product: product, price_override: nil)
      expect(variant.price).to eq(59.00)
    end

    it "uses its own override when present" do
      product = create(:product, base_price: 79.00)
      variant = create(:product_variant, product: product, price_override: 99.00)
      expect(variant.price).to eq(99.00)
    end
  end

  describe "#in_stock?" do
    it "is true when active with stock" do
      expect(build(:product_variant, active: true, stock_quantity: 3)).to be_in_stock
    end

    it "is false with zero stock" do
      expect(build(:product_variant, active: true, stock_quantity: 0)).not_to be_in_stock
    end

    it "is false when inactive" do
      expect(build(:product_variant, active: false, stock_quantity: 3)).not_to be_in_stock
    end
  end

  describe "#label" do
    it "combines size and color" do
      variant = build(:product_variant, size: :queen, color: "Sage")
      expect(variant.label).to eq("Queen / Sage")
    end
  end

  describe "back-in-stock notifications" do
    it "emails pending stock alerts when stock goes from zero to positive" do
      variant = create(:product_variant, stock_quantity: 0)
      alert = variant.stock_alerts.create!(email: "shopper@example.com")

      expect { variant.update!(stock_quantity: 5) }
        .to have_enqueued_mail(StockAlertMailer, :back_in_stock).with(alert)
      expect(alert.reload.notified_at).to be_present
    end

    it "does not notify when stock changes but stays positive" do
      variant = create(:product_variant, stock_quantity: 3)
      variant.stock_alerts.create!(email: "shopper@example.com")

      expect { variant.update!(stock_quantity: 5) }
        .not_to have_enqueued_mail(StockAlertMailer, :back_in_stock)
    end

    it "does not renotify an already-notified alert" do
      variant = create(:product_variant, stock_quantity: 0)
      alert = variant.stock_alerts.create!(email: "shopper@example.com", notified_at: 1.day.ago)

      expect { variant.update!(stock_quantity: 5) }
        .not_to have_enqueued_mail(StockAlertMailer, :back_in_stock)
    end
  end
end
