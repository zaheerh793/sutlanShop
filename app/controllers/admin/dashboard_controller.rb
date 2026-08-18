module Admin
  class DashboardController < Admin::BaseController
    TREND_DAYS = 30

    def show
      @order_counts = Order.group(:status).count
      @low_stock_variants = ProductVariant.active.where(stock_quantity: 1..5).includes(:product).order(:stock_quantity).limit(10)
      @out_of_stock_count = ProductVariant.active.where(stock_quantity: 0).count
      @recent_orders = Order.includes(:user).order(created_at: :desc).limit(8)
      @pending_reviews_count = Review.where(approved: false).count
      @customers_count = User.customer.count

      aggregates = cached_aggregates
      @total_revenue = aggregates[:total_revenue]
      @cod_outstanding = aggregates[:cod_outstanding]
      @revenue_series = aggregates[:revenue_series]
      @orders_series = aggregates[:orders_series]
      @top_products = aggregates[:top_products]
    end

    private

    # The revenue/trend aggregates scan the full committed-orders history on every
    # dashboard load — cheap today, but the first thing that'll slow down as order
    # volume grows. Everything else on this page (recent orders, stock counts) stays
    # live since those are cheap indexed lookups admins want fresh.
    def cached_aggregates
      Rails.cache.fetch("admin_dashboard/aggregates/#{Date.current}", expires_in: 15.minutes) do
        trend_scope = Order.committed.where(created_at: TREND_DAYS.days.ago.beginning_of_day..)
        {
          total_revenue: Order.committed.sum(:total_amount),
          cod_outstanding: Order.committed.cash_on_delivery.where.not(payment_status: :paid).sum(:total_amount),
          revenue_series: daily_series(TREND_DAYS, trend_scope.group("DATE(created_at)").sum(:total_amount)),
          orders_series: daily_series(TREND_DAYS, trend_scope.group("DATE(created_at)").count),
          top_products: top_products(5)
        }
      end
    end

    # `raw` keys come back as Date (SQLite) or String (some PG adapter configs) —
    # normalize both so every day in the window has an entry, even at zero.
    def daily_series(days, raw)
      normalized = raw.transform_keys { |key| key.is_a?(String) ? Date.parse(key) : key.to_date }
      start_date = days.days.ago.to_date

      (0...days).map do |offset|
        date = start_date + offset
        { date: date, value: normalized[date] || 0 }
      end
    end

    def top_products(limit)
      totals = OrderItem.joins(:order).merge(Order.committed).group(:product_id, :product_title).sum("order_items.total")
      totals.sort_by { |(_id, _title), total| -total }.first(limit).map do |(product_id, title), total|
        { product_id: product_id, title: title, total: total }
      end
    end
  end
end
