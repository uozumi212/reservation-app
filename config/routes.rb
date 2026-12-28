Rails.application.routes.draw do
  root "home#index"
  get "profiles/edit"
  get "profiles/update"
  get "profiles/show"
  get "accounts/show"
  devise_for :users,
    controllers: {
      registrations: "users/registrations"
    }

  resource :account, only: [:show]
  resource :profile, only: [:edit, :update]

  resources :reservations, only: [:index, :destroy]

  resources :rooms do
    collection do
      get :search
      get :mine
    end

    resources :reservations, only: [:new, :create, :edit, :update] do
      collection do
        post :confirm
      end
    end
  end


  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

end
