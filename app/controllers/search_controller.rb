class SearchController < ApplicationController
  MIN_QUERY_LENGTH = 2

  # Live-search fragment rendered inside the header's search popup. Real
  # matches only — no fabricated "trending searches" since this store
  # doesn't track query history yet; an empty query shows real popular
  # categories instead of a dead-empty panel.
  def suggestions
    @query = params[:q].to_s.strip

    if @query.length >= MIN_QUERY_LENGTH
      @products = Product.visible.search_by_text(@query).includes(:category).with_attached_images.limit(5)
      @categories = Category.active.where("name ILIKE ?", "%#{@query}%").limit(4)
    else
      @products = Product.none
      @categories = Category.none
      @popular_categories = nav_categories.first(6)
    end

    render layout: false
  end
end
