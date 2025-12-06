Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :users, only: [:create]
      resource :session, only: [:create, :destroy]
      resources :books
    end
  end
end
