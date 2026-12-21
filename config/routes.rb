Rails.application.routes.draw do
  root "home#show"

  resources :products do
    resources :subscribers, only: :create
  end
  resource :unsubscribe, only: :show

  resource :cart, only: :show
  resources :cart_items, only: %i[ create update destroy ]
  resource :checkout, only: :create
  resources :orders, only: %i[ index show ] do
    resource :cancellation, only: :create, module: :orders
  end

  resource :ai_access, only: %i[ show create ]
  post "mcp" => "mcp#create"

  namespace :admin do
    resources :orders, only: %i[ index show update ]
    resource :inventory, only: :show
    resources :order_test_runs, path: "bestelltests", only: %i[ index create ]
    resources :load_tests, path: "lasttests", only: %i[ index create ]
    resource :health, path: "health", only: :show
    get "zustand", to: redirect("/admin/health")  # the page's old address
    resources :mcp_calls, path: "ki-aktivitaet", only: :index
    resources :product_imports, path: "importe", only: :index do
      resource :stop, only: :create, module: :product_imports
      resource :undo, only: :create, module: :product_imports
    end
  end

  resource :session
  resource :demo_login, only: :create
  resources :passwords, param: :token

  get "up" => "rails/health#show", as: :rails_health_check
end
