Rails.application.routes.draw do
  devise_for :users, controllers: {
    sessions: "users/sessions",
    passwords: "users/passwords"
  }

  namespace :dev do
    get "auto_login", to: "auto_logins#new"
    post "auto_login", to: "auto_logins#create"
  end if Rails.env.development? || Rails.env.test?

  root to: "home#index"

  namespace :admin do
    root "dashboard#index"
    resources :users, only: [ :index, :show, :new, :create, :edit, :update ]
    resources :background_jobs, only: [ :index, :show ] do
      member do
        post :execute
      end
    end
    resources :job_configs, only: [ :index, :show, :edit, :update ]
    resources :feature_flags, only: [ :index, :create, :update, :destroy ]
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
