class Organization < ApplicationRecord
  has_many :users, dependent: :destroy
  has_many :projects, dependent: :destroy
  has_many :invitations, dependent: :destroy
  has_one :admin, -> { where(role: 'admin') }, class_name: 'User'

  enum :plan, { free: 0, premium: 1 }

  validates :name, presence: true, uniqueness: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :plan, presence: true

  def can_create_project?
    Rails.logger.info "Organization #{name} - Plan: #{plan}, Premium?: #{premium?}, Projects count: #{projects.count}"
    return true if premium?
    projects.count < 1
  end

  def project_limit
    free? ? 1 : Float::INFINITY
  end
  
  def user_limit
    free? ? 5 : Float::INFINITY
  end
  
  def can_add_user?
    return true if premium?
    users.count < user_limit
  end
  
  def file_storage_limit
    free? ? 100.megabytes : 10.gigabytes
  end
  
  def can_upload_file?(file_size)
    return true if premium?
    total_storage_used + file_size <= file_storage_limit
  end
  
  def total_storage_used
    projects.joins(:artifacts).sum { |p| p.artifacts.sum(&:file_size) }
  end
  
  def storage_usage_percentage
    return 0 if file_storage_limit == Float::INFINITY
    ((total_storage_used.to_f / file_storage_limit) * 100).round(1)
  end

  def upgrade_to_premium!
    update!(plan: 'premium')
  end

  def downgrade_to_free!
    # Keep only the first project when downgrading
    if projects.count > 1
      projects.offset(1).destroy_all
    end
    update!(plan: 'free')
  end
end
