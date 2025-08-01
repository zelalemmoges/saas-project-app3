class OrganizationsController < ApplicationController
  before_action :set_organization, only: [:show, :edit, :update, :upgrade_plan, :downgrade_plan]
  before_action :require_admin!, except: [:new, :create]
  
  def new
    redirect_to organization_path(@current_organization) if @current_organization
    @organization = Organization.new
  end

  def create
    @organization = Organization.new(organization_params)
    
    if @organization.save
      # Make the current user an admin of this organization
      current_user.update!(organization: @organization, role: 'admin')
      redirect_to @organization, notice: 'Organization was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @projects = @organization.projects.includes(:users)
    @users = @organization.users.includes(:projects)
  end

  def edit
  end

  def update
    if @organization.update(organization_params)
      redirect_to @organization, notice: 'Organization was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def upgrade_plan
    if @organization.upgrade_to_premium!
      redirect_to @organization, notice: 'Successfully upgraded to Premium plan!'
    else
      redirect_to @organization, alert: 'Failed to upgrade plan.'
    end
  end

  def downgrade_plan
    if @organization.downgrade_to_free!
      redirect_to @organization, notice: 'Successfully downgraded to Free plan. Extra projects have been removed.'
    else
      redirect_to @organization, alert: 'Failed to downgrade plan.'
    end
  end
  
  private
  
  def set_organization
    @organization = current_user.organization
    redirect_to new_organization_path, alert: 'Organization not found.' unless @organization
  end
  
  def organization_params
    params.require(:organization).permit(:name, :email)
  end
end
