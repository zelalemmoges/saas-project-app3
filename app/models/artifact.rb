class Artifact < ApplicationRecord
  belongs_to :project
  belongs_to :user
  has_one_attached :file

  validates :name, presence: true
  validates :file, presence: true

  def file_size
    file.attached? ? file.blob.byte_size : 0
  end

  def file_type
    file.attached? ? file.blob.content_type : nil
  end

  def downloadable?
    file.attached?
  end
end
