# CoursePreference model - represents a student's preference for grading a specific course
# This is a join model between Application and Course with additional preference information
# Allows students to rank courses they're interested in grading
class CoursePreference < ApplicationRecord
  # Associations
  belongs_to :application
  belongs_to :course
  
  # Validations
  validates :preference_rank, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :interest_level, presence: true, inclusion: { in: %w[high medium low] }
  validates :course_id, uniqueness: { scope: :application_id, message: "already added to this application" }
  
  # Validate that preference rank is unique within an application
  validates :preference_rank, uniqueness: { 
    scope: :application_id, 
    message: "already assigned to another course in this application" 
  }
  
  # Scopes
  scope :high_interest, -> { where(interest_level: 'high') }
  scope :medium_interest, -> { where(interest_level: 'medium') }
  scope :low_interest, -> { where(interest_level: 'low') }
  scope :by_rank, -> { order(:preference_rank) }
  
  # Delegate user to application for easier access
  delegate :user, to: :application
  
  # Instance methods
  def high_interest?
    interest_level == 'high'
  end
  
  def medium_interest?
    interest_level == 'medium'
  end
  
  def low_interest?
    interest_level == 'low'
  end
  
  # Display format
  def display_name
    "#{preference_rank}. #{course.display_name} (#{interest_level} interest)"
  end
end
