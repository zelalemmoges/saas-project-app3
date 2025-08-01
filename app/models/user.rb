class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
         # :confirmable  # Temporarily disabled for development

  belongs_to :organization, optional: true
  has_many :project_assignments, dependent: :destroy
  has_many :projects, through: :project_assignments

  enum :role, { employee: 0, admin: 1 }

  validates :first_name, :last_name, presence: true
  validates :role, presence: true

  def full_name
    "#{first_name} #{last_name}"
  end

  def needs_password_reset?
    temporary_password? || (password_created_at && password_created_at < 24.hours.ago)
  end
  
  def mark_as_temporary_password!
    update!(temporary_password: true, password_created_at: Time.current)
  end
  
  def clear_temporary_password!
    update!(temporary_password: false, password_created_at: Time.current)
  end

  # Remove the custom admin? and employee? methods
  # Rails enum automatically provides these methods
end
