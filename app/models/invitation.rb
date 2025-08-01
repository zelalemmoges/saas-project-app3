class Invitation < ApplicationRecord
  belongs_to :organization
  belongs_to :invited_by, class_name: "User"
  
  enum :role, { employee: 0, admin: 1 }
  
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :role, presence: true
  validates :email, uniqueness: { scope: :organization_id, message: "has already been invited to this organization" }
  
  before_create :generate_token
  
  scope :pending, -> { where(accepted_at: nil) }
  scope :accepted, -> { where.not(accepted_at: nil) }
  
  def full_name
    "#{first_name} #{last_name}"
  end
  
  def pending?
    accepted_at.nil?
  end
  
  def accepted?
    accepted_at.present?
  end
  
  def accept!
    update!(accepted_at: Time.current)
  end
  
  private
  
  def generate_token
    self.token = SecureRandom.urlsafe_base64(32)
  end
end
