# Recommendation model - stores instructor recommendations for students
# Supports two types:
# - general_endorsement: "This student is good; keep them in mind"
# - specific_request: "I want this student as a grader for my section next semester"
class Recommendation < ApplicationRecord
  # Define recommendation types using enum
  enum recommendation_type: { general_endorsement: 0, specific_request: 1 }
  
  # Define status using enum (for tracking recommendation lifecycle)
  enum status: { pending: 0, active: 1, fulfilled: 2, archived: 3 }
  
  # Associations
  belongs_to :instructor, class_name: 'User'
  belongs_to :student, class_name: 'User'
  belongs_to :course, optional: true
  
  # Validations
  validates :recommendation_type, presence: true
  validates :instructor_id, presence: true
  validates :student_id, presence: true
  validates :message, presence: true, length: { minimum: 10, maximum: 2000 }
  
  # For specific requests, require a course section to be provided.
  # Older code required `course_id`, but instructors sometimes only have a section number.
  # Add `section` attribute and require it for specific requests. Accept alphanumeric section IDs.
  validates :section, presence: true, if: -> { specific_request? }
  validates :section, format: { with: /\A[\w\-]+\z/, message: "can only contain letters, numbers, underscores, or dashes" }, allow_blank: true
  
  # Scopes for filtering
  scope :by_instructor, ->(instructor_id) { where(instructor_id: instructor_id) }
  scope :by_student, ->(student_id) { where(student_id: student_id) }
  scope :by_type, ->(type) { where(recommendation_type: type) }
  scope :recent, -> { order(created_at: :desc) }
  
  # Instance methods
  def display_type
    recommendation_type.humanize.titleize
  end
  
  def display_status
    status.humanize.titleize
  end
end

