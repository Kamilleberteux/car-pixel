Rails.application.routes.draw do
  root "cars#index"

  # Auth
  get    "/login",    to: "sessions#new",      as: :login
  post   "/login",    to: "sessions#create"
  delete "/logout",   to: "sessions#destroy",  as: :logout
  get    "/register", to: "registrations#new", as: :register
  post   "/register", to: "registrations#create"

  # Push notifications
  post   "/push_subscription",   to: "push_subscriptions#create"
  delete "/push_subscription",   to: "push_subscriptions#destroy"

  # Ressources principales
  resources :cars do
    resources :interventions
  end
end
