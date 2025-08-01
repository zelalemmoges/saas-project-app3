class HomeController < ApplicationController
  skip_before_action :authenticate_user!, only: [:index, :plans]
  skip_before_action :set_current_organization, only: [:index, :plans]
  
  def index
    if user_signed_in?
      @current_organization = current_user.organization
      
      if current_user.admin?
        if @current_organization
          redirect_to organization_path(@current_organization)
        else
          # Admin without organization - redirect to create one
          redirect_to new_organization_path
        end
      else
        if @current_organization
          redirect_to dashboard_path
        else
          # Employee without organization - redirect to organization selection
          redirect_to organization_selection_path
        end
      end
    end
  end

  def plans
    # Plan comparison page - accessible to all users
  end
  
  def debug_users
    @users = User.all.includes(:organization)
    render plain: @users.map { |u| "#{u.email} - #{u.organization&.name} - Temp: #{u.temporary_password?}" }.join("\n")
  end
  
  def debug_organization
    if current_user&.organization
      org = current_user.organization
      render plain: "Organization: #{org.name}\nPlan: #{org.plan}\nPremium?: #{org.premium?}\nCan create project?: #{org.can_create_project?}\nProjects count: #{org.projects.count}\nProject limit: #{org.project_limit}"
    else
      render plain: "No organization found"
    end
  end
end
