class SessionsController < Devise::SessionsController
  # Show custom login form
  def new
    render 'auth/login'
  end

  # Handle login with custom error rendering
  def create
    self.resource = warden.authenticate!(auth_options)
    set_flash_message!(:notice, :signed_in)
    sign_in(resource_name, resource)
    yield resource if block_given?
    respond_with resource, location: after_sign_in_path_for(resource)
  rescue
    # On authentication failure, stay on custom login form
    flash.now[:alert] = "Invalid email or password."
    render 'auth/login', status: :unprocessable_entity
  end

  protected

  def after_sign_out_path_for(resource_or_scope)
    new_user_session_path
  end
end