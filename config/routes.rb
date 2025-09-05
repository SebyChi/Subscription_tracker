Rails.application.routes.draw do
  resource :session
  get "/session_index", to: "sessions#index", as: :session_index
  delete "/session_destroy", to: "sessions#destroy", as: :destroy_session

  resources :users, only: [ :create, :new, :edit, :update, :destroy, :show ] do
    member do
      get :change, to: "users#change_user", as: :change
    end
  end
  get "/signup", to: "users#new", as: :signup
  patch "/preferences_update", to: "users#preference_update", as: :preferences_update

  resources :passwords, param: :token

resources :items do
  member do
    get :version, to: "items#audit", as: :audit
  end
end

resources :subscriptions do
  member do
    get :version, to: "subscriptions#audit", as: :audit
    get :advanced_edit, to: "subscriptions#advanced_edit", as: :advanced_edit
    patch :suspend, to: "subscriptions#suspend", as: :suspend
  end

  collection do
    get :export_csv
  end

  resources :subscribers, only: [ :create, :destroy ] do
    collection do
      post :toggle
    end
  end

  resources :subscribers, only: [ :destroy ]
  resources :price_histories, only: [ :index, :update ]
end

resources :monthly_expenses do
  resources :expenses, only: [ :index, :update, :destroy ] do
    collection do
      get :export_csv, to: "expenses#export_csv"
    end
  end
end

resources :subscribers, only: [ :create ] do
  collection do
    post :subscriber_all
    post :unsubscribe_all
  end
end

  get "/dashboard", to: "dashboard#show", as: :dashboard
  get "/settings", to: "dashboard#settings", as: :settings
  get "/user_management", to: "dashboard#management", as: :user_management
  get "/welcome", to: "application#welcome", as: :welcome
  get "/main", to: "application#main", as: :main
  get "/history", to: "dashboard#history_management", as: :history

  get "up", to: "rails/health#show", as: :rails_health_check

  root "application#welcome"
end
