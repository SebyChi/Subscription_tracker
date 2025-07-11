Rails.application.routes.draw do
  resource :session

  resources :passwords, param: :token

  resources :users, only: [ :create, :new ]

  resources :products

  resources :abonamentes

  resources :items

  resources :subscriptions do
    resources :subscribers, only: [ :create ]
  end

  get "/session_index", to: "sessions#index", as: :session_index
  get "/menu", to: "sessions#menu", as: :menu
  get "/signup", to: "users#new", as: :signup
  patch "/preferred_currency", to: "users#update_currency", as: :preferred_currency

  resources :subscribers, only: [ :create ] do
      collection do
        post :subscriber_all
    end
  end

  get "/dashboard", to: "application#dashboard", as: :dashboard
  root "application#dashboard"

  get "up" => "rails/health#show", as: :rails_health_check
end
