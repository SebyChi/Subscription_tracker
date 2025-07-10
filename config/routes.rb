Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token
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

  root "subscriptions#index"

  get "up" => "rails/health#show", as: :rails_health_check
end
