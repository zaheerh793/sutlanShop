Rails.application.routes.draw do
  devise_for :users, controllers: { sessions: "users/sessions", registrations: "users/registrations" }

  namespace :admin do
    root to: "dashboard#show"
    resources :categories, except: [:show]
    resources :hero_slides, except: [:show]
    resources :flash_sales, except: [:show]
    resources :products, except: [:show]
    resources :orders, only: [:index, :show, :update]
    resources :users, only: [:index, :show, :update]
    resources :reviews, only: [:index, :update, :destroy]
    resources :subscribers, only: [:index]
    resources :coupons, except: [:show]
    resources :product_requests, only: [:index, :update, :destroy]
    resources :return_requests, only: [:index, :update]
    resources :product_questions, only: [:index, :update, :destroy]
  end

  namespace :account do
    root to: "dashboard#show"
    resources :orders, only: [:index, :show] do
      member { patch :cancel }
      resource :return_request, only: [:new, :create]
    end
    resources :addresses, except: [:show]
  end

  get "search/suggestions", to: "search#suggestions", as: :search_suggestions

  resources :categories, only: [:index, :show]
  resources :products, only: [:index, :show] do
    resource :wishlist_item, only: [:create, :destroy]
    resources :reviews, only: [:create]
    resources :product_questions, only: [:create]
    member { get :quick_view }
  end
  resources :reviews, only: [:destroy]
  get "wishlist", to: "wishlist_items#index", as: :wishlist

  resources :subscribers, only: [:create]
  resources :stock_alerts, only: [:create]
  resource :coupon, only: [:create, :destroy]
  resource :order_lookup, only: [:new, :create], path: "track-order"
  resources :return_requests, only: [:create]
  resource :product_request, only: [:new, :create], path: "request-a-product"

  get "privacy-policy", to: "pages#privacy", as: :privacy_policy
  get "terms-of-service", to: "pages#terms", as: :terms_of_service
  get "shipping-policy", to: "pages#shipping_policy", as: :shipping_policy
  get "returns-policy", to: "pages#returns_policy", as: :returns_policy

  resource :cart, only: [:show]
  resources :cart_items, only: [:create, :update, :destroy]

  resource :checkout, only: [:new, :create]
  get "checkout/confirmation/:order_number", to: "checkouts#confirmation", as: :checkout_confirmation

  get "orders/:order_number/invoice", to: "invoices#show", as: :order_invoice

  namespace :webhooks do
    match "easypaisa", to: "easypaisa#callback", via: [:get, :post], as: :easypaisa_callback
    match "jazzcash", to: "jazzcash#callback", via: [:get, :post], as: :jazzcash_callback
  end

  get "sitemap.xml", to: "sitemaps#show", as: :sitemap
  get "robots.txt", to: "sitemaps#robots"

  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest, defaults: { format: :json }
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker, defaults: { format: :js }

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  root "home#index"
end
