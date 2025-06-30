Rails.application.routes.draw do
  
  
  
  resources :products
  resources :abonamentes
  resources :subscriptions
  
  

  root "products#index"


  get "up" => "rails/health#show", as: :rails_health_check

  
end
