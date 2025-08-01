class ProjectAssignmentsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_project
  before_action :set_project_assignment, only: [:destroy]
  before_action :require_admin!
  before_action :require_same_organization!

  def create
    user = @current_organization.users.find(params[:user_id])
    @project.assign_user(user)
    redirect_to @project, notice: "#{user.full_name} was assigned to the project."
  rescue ActiveRecord::RecordNotFound
    redirect_to @project, alert: "User not found."
  end

  def destroy
    user = @project_assignment.user
    @project_assignment.destroy
    redirect_to @project, notice: "#{user.full_name} was removed from the project."
  end

  private

  def set_project
    @project = Project.find(params[:project_id])
  end

  def set_project_assignment
    @project_assignment = @project.project_assignments.find(params[:id])
  end

  def require_admin!
    unless current_user.admin?
      redirect_to root_path, alert: "Access denied."
    end
  end

  def require_same_organization!
    unless current_user.organization == @project.organization
      redirect_to root_path, alert: "Access denied."
    end
  end
end
