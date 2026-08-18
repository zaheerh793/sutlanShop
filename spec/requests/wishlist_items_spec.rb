require "rails_helper"

RSpec.describe "WishlistItems", type: :request do
  let(:product) { create(:product) }
  let(:user) { create(:user) }

  before { sign_in user }

  it "adds a product to the wishlist" do
    expect {
      post product_wishlist_item_path(product)
    }.to change(WishlistItem, :count).by(1)
  end

  it "is idempotent when saved twice" do
    post product_wishlist_item_path(product)
    expect { post product_wishlist_item_path(product) }.not_to change(WishlistItem, :count)
  end

  it "removes a product from the wishlist" do
    create(:wishlist_item, user: user, product: product)
    expect { delete product_wishlist_item_path(product) }.to change(WishlistItem, :count).by(-1)
  end

  it "lists the current user's wishlisted products" do
    create(:wishlist_item, user: user, product: product)
    get wishlist_path
    expect(response.body).to include(product.title)
  end

  describe "turbo_stream response" do
    it "removes the product's card from the wishlist grid, not just its button" do
      create(:wishlist_item, user: user, product: product)

      delete product_wishlist_item_path(product), headers: { "Accept" => "text/vnd.turbo-stream.html" }

      expect(response.body).to include(%(target="wishlist_grid"))
      expect(response.body).not_to include(product.title)
    end

    it "shows the empty state once the last item is removed" do
      create(:wishlist_item, user: user, product: product)

      delete product_wishlist_item_path(product), headers: { "Accept" => "text/vnd.turbo-stream.html" }

      expect(response.body).to include("Nothing saved yet")
    end

    it "keeps other wishlisted products visible after removing one" do
      other_product = create(:product)
      create(:wishlist_item, user: user, product: product)
      create(:wishlist_item, user: user, product: other_product)

      delete product_wishlist_item_path(product), headers: { "Accept" => "text/vnd.turbo-stream.html" }

      expect(response.body).to include(other_product.title)
    end
  end
end
