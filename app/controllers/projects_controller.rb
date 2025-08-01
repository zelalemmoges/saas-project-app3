class ProjectsController < ApplicationController
  before_action :require_organization!
  before_action :set_project, only: [:show, :edit, :update, :destroy, :assign_user, :unassign_user]
  before_action :require_admin!, except: [:index, :show]
  
  def index
    @projects = current_user.admin? ? @current_organization.projects : current_user.projects
    @projects = @projects.includes(:users, :artifacts)
  end

  def show
    require_same_organization!(@project)
    # Employees can only see projects they're assigned to
    unless current_user.admin? || @project.user_assigned?(current_user)
      redirect_to projects_path, alert: 'Access denied.'
      return
    end
    @artifacts = @project.artifacts.includes(file_attachment: :blob)
  end

  def new
    unless @current_organization.can_create_project?
      redirect_to @current_organization, alert: 'Project limit reached. Upgrade to Premium to create more projects.'
      return
    end
    @project = @current_organization.projects.build
  end

  def create
    unless @current_organization.can_create_project?
      redirect_to @current_organization, alert: 'Project limit reached. Upgrade to Premium to create more projects.'
      return
    end
    
    @project = @current_organization.projects.build(project_params)
    
    if @project.save
      redirect_to @project, notice: 'Project was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    require_same_organization!(@project)
  end

  def update
    require_same_organization!(@project)
    
    if @project.update(project_params)
      redirect_to @project, notice: 'Project was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    require_same_organization!(@project)
    @project.destroy
    redirect_to projects_path, notice: 'Project was successfully deleted.'
  end

  private
  
  def set_project
    @project = Project.find(params[:id])
  end
  
  def project_params
    params.require(:project).permit(:name, :description, :completion_date)
  end
end
