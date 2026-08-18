require "rails_helper"

RSpec.describe "Admin::FlashSales", type: :request do
  before { sign_in create(:user, :admin) }

  it "lists flash sales" do
    create(:flash_sale, name: "Midnight Madness")
    get admin_flash_sales_path
    expect(response.body).to include("Midnight Madness")
  end

  it "creates a flash sale with products" do
    product = create(:product, base_price: 100.00)

    expect {
      post admin_flash_sales_path, params: {
        flash_sale: {
          name: "Weekend Blowout",
          starts_at: 1.hour.ago,
          ends_at: 1.day.from_now,
          active: "1",
          flash_sale_items_attributes: { "0" => { product_id: product.id, flash_price: "59.00" } }
        }
      }
    }.to change(FlashSale, :count).by(1).and change(FlashSaleItem, :count).by(1)

    expect(response).to redirect_to(admin_flash_sales_path)
  end

  it "re-renders the form when invalid" do
    post admin_flash_sales_path, params: { flash_sale: { name: "", starts_at: Time.current, ends_at: 1.day.from_now } }
    expect(response).to have_http_status(:unprocessable_entity)
  end

  it "updates a flash sale" do
    flash_sale = create(:flash_sale, active: true)
    patch admin_flash_sale_path(flash_sale), params: { flash_sale: { active: "0" } }
    expect(flash_sale.reload.active?).to be false
  end

  it "removes a product from a flash sale via nested attributes" do
    flash_sale = create(:flash_sale)
    item = create(:flash_sale_item, flash_sale: flash_sale)

    patch admin_flash_sale_path(flash_sale), params: {
      flash_sale: { flash_sale_items_attributes: { "0" => { id: item.id, _destroy: "1" } } }
    }

    expect(FlashSaleItem.exists?(item.id)).to be false
  end

  it "deletes a flash sale" do
    flash_sale = create(:flash_sale)
    expect { delete admin_flash_sale_path(flash_sale) }.to change(FlashSale, :count).by(-1)
  end
end
