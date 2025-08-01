class ArtifactsController < ApplicationController
  before_action :require_organization!
  before_action :set_project
  before_action :set_artifact, only: [:show, :edit, :update, :destroy]
  before_action :check_project_access
  
  def show
    if @artifact.downloadable?
      redirect_to rails_blob_path(@artifact.file, disposition: "attachment")
    else
      redirect_to @project, alert: 'File not found.'
    end
  end

  def new
    @artifact = @project.artifacts.build
  end

  def create
    @artifact = @project.artifacts.build(artifact_params)
    @artifact.user = current_user
    
    # Check storage limits for free plans
    if @artifact.file.attached?
      file_size = @artifact.file.byte_size
      unless @project.organization.can_upload_file?(file_size)
        redirect_to @project, alert: "Storage limit reached. Upgrade to Premium for more storage space."
        return
      end
    end
    
    if @artifact.save
      redirect_to @project, notice: 'Artifact was successfully uploaded.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @artifact.update(artifact_params)
      redirect_to @project, notice: 'Artifact was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @artifact.destroy
    redirect_to @project, notice: 'Artifact was successfully deleted.'
  end
  
  private
  
  def set_project
    @project = Project.find(params[:project_id])
    require_same_organization!(@project)
  end
  
  def set_artifact
    @artifact = @project.artifacts.find(params[:id])
  end
  
  def check_project_access
    # Employees can only access artifacts from projects they're assigned to
    unless current_user.admin? || @project.user_assigned?(current_user)
      redirect_to dashboard_path, alert: 'Access denied.'
    end
  end
  
  def artifact_params
    params.require(:artifact).permit(:name, :file)
  end
end
