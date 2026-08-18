module Account
  class DashboardController < Account::BaseController
    def show
      @recent_orders = current_user.orders.includes(:order_items).order(created_at: :desc).limit(5)
      @orders_count = current_user.orders.count
      @wishlist_count = current_user.wishlist_items.count
      @total_spent = current_user.orders.committed.sum(:total_amount)
      @recommended_products = recommended_products
    end

    private

    def recommended_products
      category_ids = current_user.orders.committed.joins(order_items: :product).distinct.pluck("products.category_id")
      scope = Product.visible.includes(:category, :product_variants).with_attached_images
      scope = category_ids.any? ? scope.where(category_id: category_ids) : scope.where(featured: true)
      scope.order(created_at: :desc).limit(4)
    end
  end
end
