Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :users, only: [:create]
      resource :session, only: [:create, :destroy]
      resources :books
      resources :borrowings, only: [:index, :create, :update]
      resource :dashboard, only: [:show]
    end
  end
end
