class SitemapsController < ApplicationController
  def show
    @categories = Category.active.top_level
    @products = Product.visible.order(updated_at: :desc)
  end

  def robots
    render plain: <<~TEXT
      User-agent: *
      Disallow: /admin/
      Disallow: /account/
      Disallow: /cart
      Disallow: /checkout

      Sitemap: #{sitemap_url}
    TEXT
  end
end
