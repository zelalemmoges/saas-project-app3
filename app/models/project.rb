class Project < ApplicationRecord
  belongs_to :organization
  has_many :project_assignments, dependent: :destroy
  has_many :users, through: :project_assignments
  has_many :artifacts, dependent: :destroy

  validates :name, presence: true
  validates :description, presence: true

  scope :for_organization, ->(org) { where(organization: org) }

  def assigned_users
    users
  end

  def user_assigned?(user)
    users.include?(user)
  end

  def assign_user(user)
    project_assignments.find_or_create_by(user: user)
  end

  def unassign_user(user)
    project_assignments.where(user: user).destroy_all
  end
end
