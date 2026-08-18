# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_08_08_180154) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "addresses", force: :cascade do |t|
    t.integer "address_type", default: 0, null: false
    t.string "city", null: false
    t.string "country", default: "PK", null: false
    t.datetime "created_at", null: false
    t.boolean "default", default: false, null: false
    t.string "full_name", null: false
    t.string "line1", null: false
    t.string "line2"
    t.string "phone", null: false
    t.string "postal_code", null: false
    t.string "state"
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["user_id"], name: "index_addresses_on_user_id"
  end

  create_table "cart_items", force: :cascade do |t|
    t.bigint "cart_id", null: false
    t.datetime "created_at", null: false
    t.bigint "product_variant_id", null: false
    t.integer "quantity", default: 1, null: false
    t.decimal "unit_price", precision: 10, scale: 2, null: false
    t.datetime "updated_at", null: false
    t.index ["cart_id", "product_variant_id"], name: "index_cart_items_on_cart_id_and_product_variant_id", unique: true
    t.index ["cart_id"], name: "index_cart_items_on_cart_id"
    t.index ["product_variant_id"], name: "index_cart_items_on_product_variant_id"
  end

  create_table "carts", force: :cascade do |t|
    t.datetime "abandoned_email_sent_at"
    t.datetime "created_at", null: false
    t.datetime "expires_at"
    t.string "session_id"
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["session_id"], name: "index_carts_on_session_id"
    t.index ["user_id"], name: "index_carts_on_user_id"
  end

  create_table "categories", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.bigint "parent_id"
    t.integer "position", default: 0, null: false
    t.string "slug", null: false
    t.datetime "updated_at", null: false
    t.index ["parent_id"], name: "index_categories_on_parent_id"
    t.index ["slug"], name: "index_categories_on_slug", unique: true
  end

  create_table "coupons", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.integer "discount_type", default: 0, null: false
    t.datetime "expires_at"
    t.decimal "minimum_subtotal", precision: 10, scale: 2
    t.integer "times_used", default: 0, null: false
    t.datetime "updated_at", null: false
    t.integer "usage_limit"
    t.decimal "value", precision: 10, scale: 2, null: false
    t.index ["code"], name: "index_coupons_on_code", unique: true
  end

  create_table "flash_sale_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.decimal "flash_price", precision: 10, scale: 2, null: false
    t.bigint "flash_sale_id", null: false
    t.bigint "product_id", null: false
    t.datetime "updated_at", null: false
    t.index ["flash_sale_id", "product_id"], name: "index_flash_sale_items_on_flash_sale_id_and_product_id", unique: true
    t.index ["flash_sale_id"], name: "index_flash_sale_items_on_flash_sale_id"
    t.index ["product_id"], name: "index_flash_sale_items_on_product_id"
  end

  create_table "flash_sales", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "ends_at", null: false
    t.string "name", null: false
    t.datetime "starts_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active", "starts_at", "ends_at"], name: "index_flash_sales_on_active_and_starts_at_and_ends_at"
  end

  create_table "hero_slides", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.string "cta_text", null: false
    t.string "cta_url", null: false
    t.string "eyebrow"
    t.string "headline", null: false
    t.integer "position", default: 0, null: false
    t.text "subhead"
    t.datetime "updated_at", null: false
    t.index ["active", "position"], name: "index_hero_slides_on_active_and_position"
  end

  create_table "order_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "order_id", null: false
    t.bigint "product_id"
    t.string "product_title", null: false
    t.bigint "product_variant_id"
    t.integer "quantity", default: 1, null: false
    t.string "sku"
    t.decimal "total", precision: 10, scale: 2, null: false
    t.decimal "unit_price", precision: 10, scale: 2, null: false
    t.datetime "updated_at", null: false
    t.string "variant_description"
    t.index ["order_id"], name: "index_order_items_on_order_id"
    t.index ["product_id"], name: "index_order_items_on_product_id"
    t.index ["product_variant_id"], name: "index_order_items_on_product_variant_id"
  end

  create_table "orders", force: :cascade do |t|
    t.bigint "billing_address_id"
    t.datetime "cancelled_at"
    t.string "coupon_code"
    t.datetime "created_at", null: false
    t.datetime "delivered_at"
    t.decimal "discount_amount", precision: 10, scale: 2, default: "0.0", null: false
    t.string "easypaisa_transaction_id"
    t.string "guest_email"
    t.string "jazzcash_transaction_id"
    t.string "order_number", null: false
    t.datetime "paid_at"
    t.integer "payment_method", default: 0, null: false
    t.integer "payment_status", default: 0, null: false
    t.datetime "placed_at"
    t.datetime "shipped_at"
    t.bigint "shipping_address_id", null: false
    t.decimal "shipping_amount", precision: 10, scale: 2, default: "0.0", null: false
    t.string "shipping_carrier"
    t.integer "status", default: 0, null: false
    t.decimal "subtotal", precision: 10, scale: 2, default: "0.0", null: false
    t.decimal "tax_amount", precision: 10, scale: 2, default: "0.0", null: false
    t.decimal "total_amount", precision: 10, scale: 2, default: "0.0", null: false
    t.string "tracking_number"
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["billing_address_id"], name: "index_orders_on_billing_address_id"
    t.index ["order_number"], name: "index_orders_on_order_number", unique: true
    t.index ["shipping_address_id"], name: "index_orders_on_shipping_address_id"
    t.index ["user_id"], name: "index_orders_on_user_id"
  end

  create_table "product_questions", force: :cascade do |t|
    t.text "answer"
    t.datetime "answered_at"
    t.datetime "created_at", null: false
    t.string "email"
    t.bigint "product_id", null: false
    t.text "question", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["product_id"], name: "index_product_questions_on_product_id"
    t.index ["user_id"], name: "index_product_questions_on_user_id"
  end

  create_table "product_requests", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "details"
    t.string "email", null: false
    t.string "product_name", null: false
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
  end

  create_table "product_variants", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.string "color", null: false
    t.string "color_hex"
    t.datetime "created_at", null: false
    t.decimal "price_override", precision: 10, scale: 2
    t.bigint "product_id", null: false
    t.integer "size"
    t.string "sku", null: false
    t.integer "stock_quantity", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["product_id"], name: "index_product_variants_on_product_id"
    t.index ["sku"], name: "index_product_variants_on_sku", unique: true
  end

  create_table "products", force: :cascade do |t|
    t.decimal "avg_rating", precision: 3, scale: 2, default: "0.0", null: false
    t.decimal "base_price", precision: 10, scale: 2, null: false
    t.bigint "category_id", null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.datetime "discarded_at"
    t.boolean "featured", default: false, null: false
    t.string "material"
    t.text "meta_description"
    t.string "meta_title"
    t.integer "product_type", default: 0, null: false
    t.integer "reviews_count", default: 0, null: false
    t.decimal "sale_price", precision: 10, scale: 2
    t.text "short_description"
    t.string "sku", null: false
    t.string "slug", null: false
    t.integer "status", default: 0, null: false
    t.integer "thread_count"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["category_id"], name: "index_products_on_category_id"
    t.index ["discarded_at"], name: "index_products_on_discarded_at"
    t.index ["featured"], name: "index_products_on_featured"
    t.index ["sku"], name: "index_products_on_sku", unique: true
    t.index ["slug"], name: "index_products_on_slug", unique: true
    t.index ["status"], name: "index_products_on_status"
  end

  create_table "return_requests", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "order_id", null: false
    t.text "reason", null: false
    t.integer "resolution_type", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["order_id"], name: "index_return_requests_on_order_id", unique: true
  end

  create_table "reviews", force: :cascade do |t|
    t.boolean "approved", default: true, null: false
    t.text "comment"
    t.datetime "created_at", null: false
    t.bigint "order_item_id"
    t.bigint "product_id", null: false
    t.integer "rating", null: false
    t.string "title"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.boolean "verified_purchase", default: false, null: false
    t.index ["order_item_id"], name: "index_reviews_on_order_item_id"
    t.index ["product_id"], name: "index_reviews_on_product_id"
    t.index ["user_id", "product_id"], name: "index_reviews_on_user_id_and_product_id", unique: true
    t.index ["user_id"], name: "index_reviews_on_user_id"
  end

  create_table "stock_alerts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.datetime "notified_at"
    t.bigint "product_variant_id", null: false
    t.datetime "updated_at", null: false
    t.index ["product_variant_id", "email"], name: "index_stock_alerts_on_product_variant_id_and_email", unique: true
    t.index ["product_variant_id"], name: "index_stock_alerts_on_product_variant_id"
  end

  create_table "subscribers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.datetime "unsubscribed_at"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_subscribers_on_email", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "first_name"
    t.string "last_name"
    t.string "phone"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "role", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  create_table "wishlist_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "product_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["product_id"], name: "index_wishlist_items_on_product_id"
    t.index ["user_id", "product_id"], name: "index_wishlist_items_on_user_id_and_product_id", unique: true
    t.index ["user_id"], name: "index_wishlist_items_on_user_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "addresses", "users"
  add_foreign_key "cart_items", "carts"
  add_foreign_key "cart_items", "product_variants"
  add_foreign_key "carts", "users"
  add_foreign_key "categories", "categories", column: "parent_id"
  add_foreign_key "flash_sale_items", "flash_sales"
  add_foreign_key "flash_sale_items", "products"
  add_foreign_key "order_items", "orders"
  add_foreign_key "order_items", "product_variants", on_delete: :nullify
  add_foreign_key "order_items", "products", on_delete: :nullify
  add_foreign_key "orders", "addresses", column: "billing_address_id"
  add_foreign_key "orders", "addresses", column: "shipping_address_id"
  add_foreign_key "orders", "users"
  add_foreign_key "product_questions", "products"
  add_foreign_key "product_questions", "users"
  add_foreign_key "product_variants", "products"
  add_foreign_key "products", "categories"
  add_foreign_key "return_requests", "orders"
  add_foreign_key "reviews", "order_items", on_delete: :nullify
  add_foreign_key "reviews", "products"
  add_foreign_key "reviews", "users"
  add_foreign_key "stock_alerts", "product_variants"
  add_foreign_key "wishlist_items", "products"
  add_foreign_key "wishlist_items", "users"
end
