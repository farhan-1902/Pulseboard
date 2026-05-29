Rails.application.routes.draw do
  get "devices/index"
  get "devices/show"
  get "devices/new"
  get "devices/create"
  root "devices#index"

  resources :devices, only: [:index, :show, :new, :create]

  namespace :api do
    namespace :v1 do
      get "metrics/create"
      post "metrics", to: "metrics#create"
    end
  end
end