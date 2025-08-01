class OrganizationSelectionController < ApplicationController
  skip_before_action :authenticate_user!
  skip_before_action :set_current_organization
  
  def new
    # Show organization selection form
  end
  
  def create
    organization_id = params[:organization_id]
    organization = Organization.find_by(id: organization_id)
    
    if organization
      # Store the selected organization in session for the login process
      session[:selected_organization_id] = organization.id
      redirect_to new_user_session_path, notice: "Please sign in to access #{organization.name}"
    else
      redirect_to organization_selection_path, alert: "Please select a valid organization."
    end
  end
  
  def index
    # List all organizations for selection
    @organizations = Organization.all
  end
end 