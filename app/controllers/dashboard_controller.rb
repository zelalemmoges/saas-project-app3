class DashboardController < ApplicationController
  before_action :require_organization!
  
  def index
    @projects = current_user.projects.includes(:artifacts, :users)
    @recent_artifacts = Artifact.joins(:project)
                                .where(projects: { id: @projects.ids })
                                .order(created_at: :desc)
                                .limit(5)
                                .includes(:project, file_attachment: :blob)
  end
end
