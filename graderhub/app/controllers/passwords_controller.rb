class PasswordsController < Devise::PasswordsController
  # Tell Devise to look for views in auth folder
  def self.local_prefixes
    [controller_path, 'auth']
  end

  # Show custom reset request form
  def new
    super
    render 'auth/reset'
  end

  # Show custom password edit form  
  def edit
    super
    render 'auth/edit_password'
  end

  # Handle password update with custom error handling
  def update
    self.resource = resource_class.reset_password_by_token(resource_params)
    yield resource if block_given?

    if resource.errors.empty?
      resource.unlock_access! if unlockable?(resource)
      if Devise.sign_in_after_reset_password
        flash_message = resource.active_for_authentication? ? :updated : :updated_not_active
        set_flash_message!(:notice, flash_message)
        resource.after_database_authentication
        sign_in(resource_name, resource)
      else
        set_flash_message!(:notice, :updated_not_active)
      end
      respond_with resource, location: after_resetting_password_path_for(resource)
    else
      set_minimum_password_length
      render 'auth/edit_password', status: :unprocessable_entity
    end
  end

  protected

  def after_resetting_password_path_for(resource)
    courses_path
  end
end