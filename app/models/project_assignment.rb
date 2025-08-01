class ProjectAssignment < ApplicationRecord
  belongs_to :user
  belongs_to :project

  validates :user_id, uniqueness: { scope: :project_id }
  validate :user_belongs_to_same_organization

  private

  def user_belongs_to_same_organization
    return unless user && project
    
    if user.organization != project.organization
      errors.add(:user, "must belong to the same organization as the project")
    end
  end
end
