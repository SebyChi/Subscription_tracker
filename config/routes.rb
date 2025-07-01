Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token
  resources :products
  resources :abonamentes
  resources :subscriptions

  root "subscriptions#index"

  get "up" => "rails/health#show", as: :rails_health_check
end
