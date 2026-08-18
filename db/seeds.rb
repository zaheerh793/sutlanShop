# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# In production, refuse to seed the well-known "password123" default — force
# a real password to be passed in via ADMIN_PASSWORD so the admin account is
# never left live with a publicly-guessable credential.
admin_email = ENV.fetch("ADMIN_EMAIL", "admin@example.com")
admin_password = ENV.fetch("ADMIN_PASSWORD", "password123")
if Rails.env.production? && admin_password == "password123"
  raise "Refusing to seed the admin account with the default password in production. " \
        "Set ADMIN_EMAIL and ADMIN_PASSWORD environment variables and re-run db:seed."
end

admin = User.find_or_create_by!(email: admin_email) do |user|
  user.password = admin_password
  user.password_confirmation = admin_password
  user.first_name = "Store"
  user.last_name = "Admin"
  user.role = :admin
end
puts Rails.env.production? ? "Admin user ready: #{admin.email}" : "Admin user ready: #{admin.email} / #{admin_password}"

CATEGORY_NAMES = [
  "Sheet Sets", "Fitted Sheets", "Flat Sheets", "Pillowcases",
  "Duvet Covers", "Comforters", "Bedspreads", "Mattress Protectors", "Pillow Shams"
].freeze

categories = CATEGORY_NAMES.each_with_index.map do |name, i|
  Category.find_or_create_by!(name: name) { |c| c.position = i; c.active = true }
end
puts "Categories ready: #{categories.size}"

CATEGORY_IMAGES = {
  "Sheet Sets" => "deep-teal-persian-floral-sheet-set",
  "Duvet Covers" => "rust-rose-bouquet-duvet-cover-set",
  "Comforters" => "yellow-wildflower-comforter-set",
  "Bedspreads" => "slate-rose-bedspread-set"
}.freeze

categories.each do |category|
  image_key = CATEGORY_IMAGES[category.name]
  next unless image_key

  path = Rails.root.join("db/seed_images/#{image_key}.jpg")
  next unless File.exist?(path)

  category.image.attach(io: File.open(path), filename: "#{image_key}.jpg", content_type: "image/jpeg")
end

CATEGORY_BY_PRODUCT_TYPE = {
  sheet_set: "Sheet Sets", duvet_cover: "Duvet Covers",
  comforter: "Comforters", bedspread: "Bedspreads"
}.freeze

INCLUDES_BY_PRODUCT_TYPE = {
  sheet_set: "Includes one bedsheet and 2 matching pillowcases.",
  duvet_cover: "Includes one duvet cover and 2 matching pillow shams.",
  comforter: "Includes one comforter and 2 matching pillow shams.",
  bedspread: "Includes a quilted bedspread, a flat sheet, and 4 pillow covers."
}.freeze

IMAGE_DIR = Rails.root.join("db/seed_images")

# Real catalog, built from the store owner's own supplier photos (cropped to remove
# any third-party branding/pricing so everything ships under this store's own listing).
# Where a specific design's card printed a real PKR price, that price is used directly;
# designs with no printed price use a fair market price in line with comparable designs
# in this same batch.
REAL_PRODUCTS = [
  {
    images: ["yellow-wildflower-comforter-set"], title: "Yellow Wildflower Comforter Set",
    product_type: :comforter, material: "Cotton", color: ["Yellow", "#E8C547"],
    pattern: "a yellow wildflower and vine print on a white ground",
    variants: [{ size: :queen, price: 12990 }]
  },
  {
    images: ["blush-magnolia-duvet-cover-set"], title: "Blush Magnolia Duvet Cover Set",
    product_type: :duvet_cover, material: "Cotton", color: ["Blush Pink", "#E7C7BE"],
    pattern: "a blush-pink watercolor magnolia print on white",
    variants: [{ size: :queen, price: 3990 }]
  },
  {
    images: ["blush-peony-comforter-set"], title: "Blush Peony Comforter Set",
    product_type: :comforter, material: "Cotton", color: ["Blush Pink", "#E4B8C4"],
    pattern: "a blush peony and tulip watercolor floral print",
    variants: [{ size: :queen, price: 12990 }]
  },
  {
    images: ["cornflower-ruffle-sheet-set"], title: "Cornflower Ruffle Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Cornflower Blue", "#7C93C9"],
    pattern: "a cornflower tulip print with a ruffled trim edge",
    variants: [{ size: :queen, price: 3990 }]
  },
  {
    images: ["lavender-tulip-sheet-set"], title: "Lavender Tulip Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Lavender", "#B9AEDD"],
    pattern: "a lavender and peach tulip print with a bow motif",
    variants: [{ size: :queen, price: 3990 }]
  },
  {
    images: ["powder-blue-floral-sheet-set"], title: "Powder Blue Floral Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Powder Blue", "#BFD9E8"],
    pattern: "a pale blue small-bouquet floral print",
    variants: [{ size: :queen, price: 3990 }]
  },
  {
    images: ["sage-botanical-duvet-cover-set"], title: "Sage Botanical Duvet Cover Set",
    product_type: :duvet_cover, material: "Cotton", color: ["Sage Green", "#7C8B5E"],
    pattern: "a green botanical and fern print on white",
    variants: [{ size: :queen, price: 3990 }]
  },
  {
    images: ["lilac-ditsy-floral-duvet-set"], title: "Lilac Ditsy Floral Duvet Set",
    product_type: :duvet_cover, material: "Cotton", color: ["Lilac", "#C7B8DE"],
    pattern: "a lilac ditsy floral print with solid lavender accent panels",
    variants: [{ size: :queen, price: 3990 }]
  },
  {
    images: ["amber-leaf-vine-sheet-set"], title: "Amber Leaf Vine Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Navy", "#28344E"],
    pattern: "an amber and teal leaf-vine print with a navy border",
    variants: [{ size: :king, price: 2999 }, { size: :twin, price: 3199 }]
  },
  {
    images: ["charcoal-basketweave-sheet-set"], title: "Charcoal Basketweave Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Charcoal", "#333333"],
    pattern: "a black and white basketweave lattice print",
    variants: [{ size: :king, price: 3990 }, { size: :twin, price: 4190 }]
  },
  {
    images: ["teal-rose-bouquet-sheet-set"], title: "Teal Rose Bouquet Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Teal", "#2F6B6B"],
    pattern: "a teal, pink and brown rose bouquet print with a striped border",
    variants: [{ size: :king, price: 3990 }, { size: :twin, price: 4190 }]
  },
  {
    images: ["golden-floral-sheet-set"], title: "Golden Floral Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Gold", "#C9A227"],
    pattern: "a gold and grey floral print with a striped border",
    variants: [{ size: :king, price: 3799 }, { size: :twin, price: 3999 }]
  },
  {
    images: ["deep-teal-persian-floral-sheet-set"], title: "Deep Teal Persian Floral Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Deep Teal", "#1F4B4B"],
    pattern: "a deep teal Persian-style floral damask print",
    variants: [{ size: :king, price: 3990 }, { size: :twin, price: 4190 }]
  },
  {
    images: ["periwinkle-floral-sheet-set"], title: "Periwinkle Floral Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Periwinkle", "#8B96D9"],
    pattern: "a periwinkle floral bouquet print on a geometric-dot ground",
    variants: [{ size: :king, price: 3799 }, { size: :twin, price: 3999 }]
  },
  {
    images: ["burgundy-peony-sheet-set"], title: "Burgundy Peony Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Burgundy", "#6E2A35"],
    pattern: "a burgundy and cream peony print with a striped border",
    variants: [{ size: :king, price: 2999 }, { size: :twin, price: 3199 }]
  },
  {
    images: ["camel-poppy-outline-sheet-set"], title: "Camel Poppy Outline Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Camel", "#C4A171"],
    pattern: "a white poppy outline print on a camel ground",
    variants: [{ size: :king, price: 3799 }, { size: :twin, price: 3999 }]
  },
  {
    images: ["blush-persian-medallion-sheet-set"], title: "Blush Persian Medallion Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Blush", "#E3B79A"],
    pattern: "a blush Persian-medallion print with light blue floral accents",
    variants: [{ size: :king, price: 3799 }, { size: :twin, price: 3999 }]
  },
  {
    images: ["emerald-damask-sheet-set"], title: "Emerald Damask Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Emerald", "#4F6B4A"],
    pattern: "a green, gold and brown damask diamond print",
    variants: [{ size: :king, price: 2999 }, { size: :twin, price: 3199 }]
  },
  {
    images: ["sand-moroccan-lattice-sheet-set"], title: "Sand Moroccan Lattice Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Sand", "#D8C7A9"],
    pattern: "a sand and teal Moroccan diamond-lattice print",
    variants: [{ size: :king, price: 3990 }, { size: :twin, price: 4190 }]
  },
  {
    images: ["rose-blossom-sheet-set"], title: "Rose Blossom Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Rose", "#D98CA0"],
    pattern: "a pink rose bouquet print with a ditsy rosebud filler",
    variants: [{ size: :king, price: 3799 }, { size: :twin, price: 3999 }]
  },
  {
    images: ["taupe-daisy-medallion-sheet-set"], title: "Taupe Daisy Medallion Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Taupe", "#A69783"],
    pattern: "a taupe and white daisy-medallion print with a diamond border",
    variants: [{ size: :king, price: 3799 }, { size: :twin, price: 3999 }]
  },
  {
    images: ["navy-coral-rose-sheet-set"], title: "Navy Coral Rose Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Navy", "#1F2A44"],
    pattern: "a navy ground with a coral and pink rose bouquet print",
    variants: [{ size: :king, price: 2999 }, { size: :twin, price: 3199 }]
  },
  {
    images: ["beige-ogee-damask-sheet-set"], title: "Beige Ogee Damask Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Beige", "#D8C3A5"],
    pattern: "a beige ogee damask print with teal floral accents",
    variants: [{ size: :king, price: 3990 }, { size: :twin, price: 4190 }]
  },
  {
    images: ["charcoal-floral-medallion-sheet-set"], title: "Charcoal Floral Medallion Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Charcoal", "#3B3B3B"],
    pattern: "a charcoal ground with a cream and pink floral medallion print",
    variants: [{ size: :king, price: 3990 }, { size: :twin, price: 4190 }]
  },
  {
    images: ["mustard-moroccan-medallion-sheet-set"], title: "Mustard Moroccan Medallion Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Teal", "#2C5F63"],
    pattern: "a teal and mustard Moroccan-medallion print on navy",
    variants: [{ size: :king, price: 3799 }, { size: :twin, price: 3999 }]
  },
  {
    images: ["navy-crosshatch-check-sheet-set"], title: "Navy Crosshatch Check Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Navy", "#3E5C82"],
    pattern: "a navy, cream and blue paint-stroke crosshatch print",
    variants: [{ size: :full, price: 3499 }, { size: :twin, price: 3999 }]
  },
  {
    images: ["sage-herb-sprig-sheet-set"], title: "Sage Herb Sprig Sheet Set",
    product_type: :sheet_set, material: "Percale Cotton", color: ["Sage", "#7C8B5E"],
    pattern: "green herb and lavender sprigs on a cream ground",
    variants: [{ size: :queen, price: 4290 }]
  },
  {
    images: ["blush-wildflower-stripe-sheet-set"], title: "Blush Wildflower Stripe Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Blush", "#E9B7B0"],
    pattern: "a blush wildflower vine print with a candy-stripe reverse",
    variants: [{ size: :full, price: 3499 }, { size: :twin, price: 3999 }]
  },
  {
    images: ["lavender-magnolia-sheet-set"], title: "Lavender Magnolia Sheet Set",
    product_type: :sheet_set, material: "Percale Cotton", color: ["Lavender", "#C3B7DC"],
    pattern: "teal watercolor leaves and cream magnolia flowers on lavender",
    variants: [{ size: :queen, price: 4290 }]
  },
  {
    images: ["slate-rose-bedspread-set"], title: "Slate Rose Bedspread Set",
    product_type: :bedspread, material: "Cotton", color: ["Slate Blue", "#4F6C87"],
    pattern: "slate-blue watercolor roses on a cream ground, quilted",
    variants: [{ size: :king, price: 11999 }]
  },
  {
    images: ["violet-floral-vine-bedspread-set"], title: "Violet Floral Vine Bedspread Set",
    product_type: :bedspread, material: "Cotton", color: ["Violet", "#6E5A88"],
    pattern: "a violet and green floral vine print on cream",
    variants: [{ size: :king, price: 4590 }, { size: :twin, price: 4990 }]
  },
  {
    images: ["taupe-moroccan-tile-sheet-set"], title: "Taupe Moroccan Tile Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Taupe", "#8C8172"],
    pattern: "a taupe Moroccan-tile medallion print with scrollwork detailing",
    variants: [{ size: :king, price: 2799 }, { size: :twin, price: 2999 }]
  },
  {
    images: ["tan-aztec-geometric-sheet-set"], title: "Tan Aztec Geometric Sheet Set",
    product_type: :sheet_set, material: "Percale Cotton", color: ["Tan", "#C7A97C"],
    pattern: "a tan aztec-style diamond and triangle geometric print",
    variants: [{ size: :queen, price: 4290 }]
  },
  {
    images: ["crimson-rose-vine-sheet-set"], title: "Crimson Rose Vine Sheet Set",
    product_type: :sheet_set, material: "100% Cotton", color: ["Crimson", "#8C2F2F"],
    pattern: "a red, blue and tan rose vine print on cream",
    variants: [{ size: :queen, price: 3000 }]
  },
  {
    images: ["blush-chevron-rose-sheet-set"], title: "Blush Chevron Rose Sheet Set",
    product_type: :sheet_set, material: "Percale Cotton", color: ["Pink", "#D98FAE"],
    pattern: "a pink chevron border with a rose bouquet print",
    variants: [{ size: :queen, price: 4290 }]
  },
  {
    images: ["maroon-rose-vine-sheet-set", "maroon-rose-vine-sheet-set-2"], title: "Maroon Rose Vine Sheet Set",
    product_type: :sheet_set, material: "100% Cotton", color: ["Maroon", "#5C1F2A"],
    pattern: "a deep maroon rose print with grey vine leaves on white",
    variants: [{ size: :queen, price: 3000 }]
  },
  {
    images: ["charcoal-herringbone-rose-sheet-set"], title: "Charcoal Herringbone Rose Sheet Set",
    product_type: :sheet_set, material: "100% Cotton", color: ["Charcoal", "#4A4A4A"],
    pattern: "a charcoal rose print over a herringbone ground",
    variants: [{ size: :queen, price: 3000 }]
  },
  {
    images: ["green-fern-sprig-sheet-set"], title: "Green Fern Sprig Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Green", "#5A6B3F"],
    pattern: "green fern sprigs with rust-orange accent leaves on cream",
    variants: [{ size: :queen, price: 3990 }]
  },
  {
    images: ["dusty-rose-leaf-branch-sheet-set"], title: "Dusty Rose Leaf Branch Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Dusty Rose", "#C79BA0"],
    pattern: "green leaf branches with small cream flowers on a mauve ground",
    variants: [{ size: :queen, price: 3990 }]
  },
  {
    images: ["taupe-ditsy-floral-sheet-set"], title: "Taupe Ditsy Floral Sheet Set",
    product_type: :sheet_set, material: "100% Cotton", color: ["Taupe", "#A08F73"],
    pattern: "a small taupe ditsy floral print with rust and brown blossoms",
    variants: [{ size: :queen, price: 3000 }]
  },
  {
    images: ["dusty-purple-rose-sheet-set"], title: "Dusty Purple Rose Sheet Set",
    product_type: :sheet_set, material: "100% Cotton", color: ["Dusty Purple", "#8E7590"],
    pattern: "a dusty-purple rose print with grey-green leaves on cream",
    variants: [{ size: :queen, price: 3000 }]
  },
  {
    images: ["rust-rose-bouquet-duvet-cover-set"], title: "Rust Rose Bouquet Duvet Cover Set",
    product_type: :duvet_cover, material: "Cotton", color: ["Rust", "#B25A34"],
    pattern: "a rust-orange rose bouquet print on cream linen-textured ground",
    variants: [{ size: :queen, price: 3990 }]
  },
  {
    images: ["orchid-floral-bouquet-sheet-set"], title: "Orchid Floral Bouquet Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Orchid", "#B98CBE"],
    pattern: "pink and purple floral bouquets on a cream ground",
    variants: [{ size: :king, price: 4590 }, { size: :twin, price: 4990 }]
  },
  {
    images: ["rosewood-vine-sheet-set"], title: "Rosewood Vine Sheet Set",
    product_type: :sheet_set, material: "Percale Cotton", color: ["Rosewood", "#8C4B54"],
    pattern: "a pink and maroon rose vine print on cream",
    variants: [{ size: :king, price: 4590 }, { size: :twin, price: 4990 }]
  },
  {
    images: ["stone-diamond-trellis-sheet-set"], title: "Stone Diamond Trellis Sheet Set",
    product_type: :sheet_set, material: "Cotton", color: ["Stone", "#9B9B93"],
    pattern: "a grey and cream diamond trellis geometric print",
    variants: [{ size: :full, price: 3499 }, { size: :twin, price: 3999 }]
  }
].freeze

destroyed = Product.count
Product.destroy_all
puts "Cleared #{destroyed} previous product(s)."

products_created = 0

REAL_PRODUCTS.each_with_index do |data, index|
  category = categories.find { |c| c.name == CATEGORY_BY_PRODUCT_TYPE.fetch(data[:product_type]) }
  color_name, color_hex = data[:color]
  sku = "LC-#{1000 + index}"

  product = Product.create!(
    title: data[:title],
    description: "#{data[:title]} — #{data[:pattern]}, in soft #{data[:material].downcase}. " \
                  "#{INCLUDES_BY_PRODUCT_TYPE.fetch(data[:product_type])} Machine washable in cold water.",
    short_description: data[:pattern].capitalize,
    category: category,
    sku: sku,
    base_price: data[:variants].map { |v| v[:price] }.min,
    material: data[:material],
    product_type: data[:product_type],
    status: :published,
    featured: index < 8
  )

  data[:variants].each_with_index do |variant, vi|
    lowest = data[:variants].map { |v| v[:price] }.min
    product.product_variants.create!(
      size: variant[:size],
      color: color_name,
      color_hex: color_hex,
      sku: "#{sku}-#{vi}",
      price_override: variant[:price] == lowest ? nil : variant[:price],
      stock_quantity: rand(4..40),
      active: true
    )
  end

  data[:images].each do |image_key|
    path = IMAGE_DIR.join("#{image_key}.jpg")
    next unless File.exist?(path)

    product.images.attach(
      io: File.open(path), filename: "#{image_key}.jpg", content_type: "image/jpeg"
    )
  end

  products_created += 1
end

puts "Products ready: #{Product.count} (#{products_created} newly created), variants: #{ProductVariant.count}"
