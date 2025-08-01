class Users::SessionsController < Devise::SessionsController
  before_action :check_organization_selection, only: [:new]
  
  def create
    # Check if user exists and belongs to the selected organization
    user = User.find_by(email: params[:user][:email])
    
    if user && session[:selected_organization_id]
      selected_org = Organization.find_by(id: session[:selected_organization_id])
      
      if user.organization != selected_org
        redirect_to organization_selection_path, alert: "You don't have access to this organization."
        return
      end
    end
    
    # For debugging: log the login attempt
    Rails.logger.info "Login attempt for email: #{params[:user][:email]}"
    Rails.logger.info "User found: #{user.present?}"
    Rails.logger.info "User organization: #{user&.organization&.name}" if user
    
    # Proceed with normal Devise authentication
    super
  end
  
  def destroy
    # Clear the selected organization from session
    session.delete(:selected_organization_id)
    super
  end
  
  private
  
  def check_organization_selection
    # If no organization is selected, redirect to organization selection
    unless session[:selected_organization_id] || params[:admin_login]
      redirect_to organization_selection_path
    end
  end
  
  def after_sign_in_path_for(resource)
    if resource.admin?
      # Admins go to their organization page
      resource.organization ? organization_path(resource.organization) : new_organization_path
    else
      # Employees go to dashboard
      dashboard_path
    end
  end
end 