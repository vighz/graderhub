# Rails application routes configuration
# This file defines all the URL patterns and maps them to controller actions
Rails.application.routes.draw do
  get "sections/index"
  get "sections/new"
  get "sections/create"
  get "sections/edit"
  get "sections/update"
  get "sections/destroy"
  # Devise routes with custom controllers
  devise_for :users, skip: [:sessions, :registrations, :passwords], controllers: {
    registrations: 'registrations',
    sessions: 'sessions',
    passwords: 'passwords'
  }

  # Root route
  root "home#index"

  # Custom auth routes
  devise_scope :user do
    # Session routes (login/logout) - using custom controller
    get "/login", to: "sessions#new", as: :new_user_session
    post "/users/sign_in", to: "sessions#create", as: :user_session
    delete "/users/sign_out", to: "devise/sessions#destroy", as: :destroy_user_session
    
    # Registration routes (signup) - using custom controller
    get "/signup", to: "auth#signup", as: :new_user_registration
    post "/users", to: "registrations#create", as: :user_registration
    
    # Change password for logged-in users
    # GET /account/password - Show change password form
    get "/account/password", to: "registrations#edit", as: :edit_user_registration
    # PUT/PATCH /users - Update password
    put "/users", to: "registrations#update"
    patch "/users", to: "registrations#update", as: :user_registration_update
    
    # Password reset routes (for logged-out users) - using custom controller
    get "/password/reset", to: "passwords#new", as: :new_user_password
    post "/users/password", to: "passwords#create", as: :user_password
    get "/users/password/edit", to: "passwords#edit", as: :edit_user_password
    patch "/users/password", to: "passwords#update"
    put "/users/password", to: "passwords#update"
  end

  # Admin namespace for user management and dashboard
  namespace :admin do
    # Dashboard - main admin overview page
    get 'dashboard', to: 'dashboard#index', as: 'dashboard'
    post 'sections/create', to: 'dashboard#create_section', as: 'create_section'
    delete 'sections/:id', to: 'dashboard#delete_section', as: 'delete_section'
    patch 'sections/:id/update_graders_required', to: 'dashboard#update_graders_required', as: 'update_section_graders'
    
    get "users/index"
    resources :users, only: [] do
      member do
        patch :approve
        delete :reject
      end
    end
  end

  # Courses routes
  resources :courses do
    # Collection routes apply to the entire collection of courses (not individual courses)
    collection do
      # Custom route for reloading courses from OSU API
      # POST /courses/reload_from_api - Admin-only action to refresh course catalog
      # The 'as: :reload' creates a named route helper: reload_courses_path
      post :reload_from_api, as: :reload
    end

    # Nested sections routes go here
    resources :sections
  end

  # Semesters routes
  resources :semesters
  
  # Recommendations routes - for instructor recommendation submissions
  resources :recommendations, only: [:index, :show, :new, :create, :destroy]
  
  # Applications routes - for grading position applications
  resources :applications do
    member do
      patch :approve    # Admin can approve applications
      patch :reject     # Admin can reject applications
    end
  end
end
