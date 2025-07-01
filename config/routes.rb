Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token
  resources :products
  resources :abonamentes
  resources :items
  resources :subscriptions do
    resources :subscribers, only: [ :create ]
  end

  root "subscriptions#index"

  get "up" => "rails/health#show", as: :rails_health_check
end
