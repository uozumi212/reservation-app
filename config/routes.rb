Rails.application.routes.draw do
  root "home#index"

  devise_for :users,
    controllers: {
      registrations: "users/registrations"
    }

  resource :account, only: [ :show ]
  resource :profile, only: [ :show, :edit, :update ]

  resources :reservations, only: [ :index, :destroy ]

  resources :rooms do
    collection do
      get :search
      get :mine
    end

    post "rooms/:room_id/reservations/confirm", to: "reservations#confirm"

    resources :reservations, only: [ :new, :create, :edit, :update ] do
      collection do
        post :confirm
        get :confirm
      end
    end
  end


  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
end
