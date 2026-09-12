class ApplicationController < ActionController::Base
  before_action :configure_permitted_parameters, if: :devise_controller?

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:role])
    devise_parameter_sanitizer.permit(:account_update, keys: [:role])
  end

  def require_admin
    unless current_user&.admin?
      flash[:alert] = "You must be an administrator to access this page."
      redirect_to root_path
    end
  end

  def require_instructor_or_admin
    unless current_user && (current_user.instructor? || current_user.admin?)
      flash[:alert] = "You must be an instructor or administrator to access this page."
      redirect_to root_path
    end
  end
  
  def after_sign_in_path_for(resource)
    if resource.admin?
      admin_dashboard_path
    elsif resource.instructor?
      courses_path
    else
      courses_path
    end
  end
end
