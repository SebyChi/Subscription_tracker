Rails.application.routes.draw do
  resource :session
  get "/session_index", to: "sessions#index", as: :session_index
  get "/menu", to: "sessions#menu", as: :menu
  resources :passwords, param: :token
  resources :users, only: [ :create, :new ]
  get "/signup", to: "users#new", as: :signup
  # get "/session_index", to: "sessions#index"
  resources :products
  resources :abonamentes
  resources :items
  resources :subscriptions do
    resources :subscribers, only: [ :create ]
  end

  resources :subscribers, only: [ :create ] do
      collection do
        post :subscriber_all
      end
    end

    patch "/preferred_currency", to: "users#update_currency", as: :preferred_currency


    root "sessions#index"


  get "up" => "rails/health#show", as: :rails_health_check
end
