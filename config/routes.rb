Rails.application.routes.draw do
  
  get "/products", to: "products#index"
  get "/abonamente", to:"abonamente#index"
  post "/products", to:"products#create"
  get "/products/:id/edit", to: "products#edit"


  resource:products
  resource:abonamente
  
  get "/products/:id", to:"products#show", as: "product"
  get "abonamente/:id", to:"abonamente#show", as: "abonament"

  root "products#index"


  get "up" => "rails/health#show", as: :rails_health_check

  
end
