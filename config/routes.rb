Rails.application.routes.draw do
  
  get "/products", to: "products#index"
  get "/abonamente", to:"abonamente#index"
  get "/subscriptions", to:"subscriptions#index"
  post "/products", to:"products#create"
  post "/abonamente", to:"abonamente#create"
 
  
  resource:products
  resource:abonamentes
  resource:subscriptions
  
  get "/products/:id", to:"products#show", as: "product"
  get "/abonamente/:id", to:"abonamente#show", as: "abonament"
  get "/subscriptions/:id", to:"subscriptions#show", as: "subscription"

  root "products#index"


  get "up" => "rails/health#show", as: :rails_health_check

  
end
