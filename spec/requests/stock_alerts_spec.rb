require "rails_helper"

RSpec.describe "StockAlerts", type: :request do
  it "records a stock alert for an out-of-stock variant" do
    variant = create(:product_variant, stock_quantity: 0)

    expect {
      post stock_alerts_path, params: { product_variant_id: variant.id, email: "shopper@example.com" }
    }.to change(StockAlert, :count).by(1)
  end

  it "is idempotent for the same variant and email" do
    variant = create(:product_variant, stock_quantity: 0)
    post stock_alerts_path, params: { product_variant_id: variant.id, email: "shopper@example.com" }

    expect {
      post stock_alerts_path, params: { product_variant_id: variant.id, email: "shopper@example.com" }
    }.not_to change(StockAlert, :count)
  end
end
