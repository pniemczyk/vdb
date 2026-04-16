Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  # Mount the vdb ERD visualiser at /dev/erd (development only)
  mount Vdb::Engine, at: "/dev/erd"

  root "posts#index"

  resources :posts, only: %i[index show]
  resources :users, only: %i[index show]
  resources :reviewers, only: %i[index show]
end
