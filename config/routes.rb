# frozen_string_literal: true

Rails.application.routes.draw do
  mount ActionCable.server => "/cable"

  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      post "auth/register", to: "auth#register"
      post "auth/refresh", to: "auth#refresh"
      post "auth/login", to: "auth#login"
      delete "auth/logout", to: "auth#logout"

      resource :profile, only: [ :show, :update ], controller: "profiles" do
        put :password, on: :member
      end

      resource :organization, only: [ :show, :update ], controller: "organizations" do
        get :members, on: :member
      end

      resources :tasks do
        resources :comments, only: [ :index, :create ]
      end
    end
  end
end
