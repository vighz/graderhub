# Custom registrations controller for handling user signup and password changes
# Extends Devise's RegistrationsController to add custom behavior
class RegistrationsController < Devise::RegistrationsController
  # Ensure user is logged in for edit and update actions (password change)
  before_action :authenticate_user!, only: [:edit, :update]
  
  # Override new to set @user for the signup form
  def new
    @user = User.new
    render 'auth/signup'
  end

  # Override create to handle signup errors properly
  def create
    build_resource(sign_up_params)

    if resource.save
      if resource.active_for_authentication?
        set_flash_message! :notice, :signed_up
        sign_up(resource_name, resource)
        respond_with resource, location: after_sign_up_path_for(resource)
      else
        set_flash_message! :notice, :"signed_up_but_#{resource.inactive_message}"
        expire_data_after_sign_in!
        respond_with resource, location: after_inactive_sign_up_path_for(resource)
      end
    else
      # On error, re-render the custom signup form with errors
      clean_up_passwords resource
      @user = resource
      render 'auth/signup', status: :unprocessable_entity
    end
  end
  
  # Show change password form for logged-in users
  def edit
    render 'auth/change_password'
  end
  
  # Update password for logged-in users
  # Requires current password for security
  def update
    self.resource = resource_class.to_adapter.get!(send(:"current_#{resource_name}").to_key)
    prev_unconfirmed_email = resource.unconfirmed_email if resource.respond_to?(:unconfirmed_email)

    # Attempt to update the password with current password verification
    resource_updated = update_resource(resource, account_update_params)
    yield resource if block_given?
    
    if resource_updated
      # Sign in user again after password change (keeps them logged in)
      bypass_sign_in resource, scope: resource_name if sign_in_after_change_password?

      if is_flashing_format?
        flash_key = update_needs_confirmation?(resource, prev_unconfirmed_email) ?
          :update_needs_confirmation : :updated
        set_flash_message :notice, flash_key
      end
      respond_with resource, location: after_update_path_for(resource)
    else
      # On error, re-render the change password form with errors
      clean_up_passwords resource
      set_minimum_password_length
      render 'auth/change_password', status: :unprocessable_entity
    end
  end

  protected

  # Redirect students to courses after signup
  # Redirect instructors/admins to login (they need approval first)
  def after_sign_up_path_for(resource)
    if resource.student?
      courses_path
    else
      new_user_session_path
    end
  end

  # Redirect to login after inactive signup (pending approval)
  def after_inactive_sign_up_path_for(resource)
    new_user_session_path
  end
  
  # Redirect to courses after password update
  def after_update_path_for(resource)
    courses_path
  end
  
  # Update resource with password using current password verification
  # This is more secure than just updating directly
  def update_resource(resource, params)
    resource.update_with_password(params)
  end
  
  # Permit only password-related parameters for security
  def account_update_params
    params.require(:user).permit(:current_password, :password, :password_confirmation)
  end
end