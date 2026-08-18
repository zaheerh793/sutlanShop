module ProductImagesHelper
  FALLBACK_PALETTE = %w[#0A0A0A #0F6B45 #2B2B2B #34A67A #1A1A1A #0A4A30 #3A3A3A].freeze

  # Elegant, color-driven "folded fabric" placeholder used until a real product
  # photo is uploaded. Derives its palette from the product's own variant colors
  # so the storefront never shows a broken image or unrelated stock photo.
  def product_placeholder_svg(product)
    hex = product.product_variants.first&.color_hex.presence ||
          FALLBACK_PALETTE[product.id.to_i % FALLBACK_PALETTE.length]
    placeholder_svg(hex: hex, key: "product-#{product.id}")
  end

  def category_placeholder_svg(category)
    hex = FALLBACK_PALETTE[category.id.to_i % FALLBACK_PALETTE.length]
    placeholder_svg(hex: hex, key: "category-#{category.id}")
  end

  private

  def placeholder_svg(hex:, key:)
    r, g, b = hex_to_rgb(hex)
    light = rgb_css(shift(r, 55), shift(g, 55), shift(b, 55))
    dark  = rgb_css(shift(r, -35), shift(g, -35), shift(b, -35))

    render partial: "shared/placeholder_svg", locals: { grad_id: "grad-#{key}", light: light, dark: dark }
  end

  def hex_to_rgb(hex)
    hex = hex.delete("#")
    hex.chars.each_slice(2).map { |pair| pair.join.to_i(16) }
  end

  def shift(value, amount)
    (value + amount).clamp(0, 255)
  end

  def rgb_css(r, g, b)
    "rgb(#{r}, #{g}, #{b})"
  end
end
