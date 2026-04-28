Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
  namespace :api do
    resources :users, only: [:create]

    resources :posts, only: [:index, :create] do
      resources :ratings, only: [:create], controller: "ratings"
      collection do
        get :top
        get :ips_by_authors
      end
    end
  end
end
