# Rails application routes configuration
# This file defines all the URL patterns and maps them to controller actions
Rails.application.routes.draw do
  # Root route
  root "home#index"

  # Courses routes
  resources :courses do
    # Collection routes apply to the entire collection of courses (not individual courses)
    collection do
      # Custom route for reloading courses from OSU API
      # POST /courses/reload_from_api - Admin-only action to refresh course catalog
      # The 'as: :reload' creates a named route helper: reload_courses_path
      post :reload_from_api, as: :reload
    end
  end

end
