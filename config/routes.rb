Rails.application.routes.draw do
  resource :session

  resources :passwords, param: :token

  resources :users, only: [ :create, :new, :edit, :update ]

  resources :products

  resources :abonamentes

  resources :items

  resources :subscriptions do
    resources :subscribers, only: [ :create, :destroy ]
  end

  get "/session_index", to: "sessions#index", as: :session_index
  get "/signup", to: "users#new", as: :signup
  patch "/preferred_currency", to: "users#update_currency", as: :preferred_currency
  get "/dashboard", to: "dashboard#show", as: :dashboard
  get "/welcome", to: "application#welcome", as: :welcome
  delete "/session_destroy", to: "sessions#destroy", as: :destroy_session
  get "/settings", to: "dashboard#setting", as: :settings
  get "/main", to: "application#main", as: :main
  get "/item/:id/version", to: "items#audit", as: :item_audit
  get "/subscription/:id/version", to: "subscriptions#audit", as: :subscription_audit
  get "/user_management", to: "dashboard#management", as: :user_management


  resources :subscribers, only: [ :create ] do
      collection do
        post :subscriber_all
        post :unsubscribe_all
    end
  end


  root "application#welcome"

  get "up" => "rails/health#show", as: :rails_health_check
end
