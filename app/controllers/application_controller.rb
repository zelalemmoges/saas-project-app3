class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  
  before_action :authenticate_user!, unless: :devise_controller?
  before_action :configure_permitted_parameters, if: :devise_controller?
  before_action :set_current_organization, unless: :devise_controller?
  
  protected
  
  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:first_name, :last_name, :role])
    devise_parameter_sanitizer.permit(:account_update, keys: [:first_name, :last_name])
  end
  
  def set_current_organization
    @current_organization = current_user&.organization
  end
  
  def require_admin!
    unless current_user&.admin?
      redirect_to root_path, alert: 'Access denied.'
      return
    end
  end
  
  def require_organization!
    unless @current_organization
      redirect_to new_organization_path, alert: 'Please create or join an organization first.'
      return
    end
  end
  
  def require_same_organization!(resource)
    unless resource.organization == @current_organization
      redirect_to root_path, alert: 'Access denied.'
      return
    end
  end
end
