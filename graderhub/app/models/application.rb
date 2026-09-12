# Application model - represents a student's application for a grading position
# Students submit applications to express interest in grading specific courses
# Applications include availability, qualifications, and course preferences
class Application < ApplicationRecord
  # Associations
  belongs_to :user
  has_many :course_preferences, dependent: :destroy
  has_many :courses, through: :course_preferences
  
  # Constants
  VALID_YEARS = ['Freshman', 'Sophomore', 'Junior', 'Senior', 'Graduate'].freeze
  
  # Validations
  validates :status, presence: true, inclusion: { in: %w[pending approved rejected] }
  validates :available_hours, presence: true, numericality: { greater_than: 0, less_than_or_equal_to: 40 }
  validates :gpa, numericality: { greater_than_or_equal_to: 0.0, less_than_or_equal_to: 4.0 }, allow_nil: true
  validates :term, presence: true
  validates :user_id, uniqueness: { scope: :term, message: "can only have one application per term" }
  validates :year, inclusion: { in: VALID_YEARS }, allow_nil: true
  validates :major, length: { maximum: 100 }, allow_nil: true
  validates :student_id, length: { maximum: 20 }, allow_nil: true
  
  # Ensure only students can create applications
  validate :user_must_be_student
  
  # Scopes for filtering
  scope :pending, -> { where(status: 'pending') }
  scope :approved, -> { where(status: 'approved') }
  scope :rejected, -> { where(status: 'rejected') }
  scope :for_term, ->(term) { where(term: term) }
  scope :recent, -> { order(created_at: :desc) }
  
  # Instance methods
  def pending?
    status == 'pending'
  end
  
  def approved?
    status == 'approved'
  end
  
  def rejected?
    status == 'rejected'
  end
  
  def approve!
    update(status: 'approved')
  end
  
  def reject!
    update(status: 'rejected')
  end
  
  # Get courses ranked by preference
  def preferred_courses
    course_preferences.order(:preference_rank).includes(:course)
  end
  
  # Display name for the application
  def display_name
    "#{user.name} - #{term_name}"
  end
  
  # Human-readable term name
  def term_name
    case term
    when '1258' then 'Autumn 2025'
    when '1252' then 'Summer 2025'
    when '1248' then 'Spring 2025'
    when '1244' then 'Spring 2024'
    else term
    end
  end
  
  private
  
  def user_must_be_student
    if user && !user.student?
      errors.add(:user, "must be a student to submit an application")
    end
  end
end
