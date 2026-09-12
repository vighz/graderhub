class Assignment < ApplicationRecord
  belongs_to :section
  belongs_to :user  # the grader assigned to this section
  
  validates :status, presence: true
  validates :user_id, uniqueness: { scope: :section_id, message: "is already assigned to this section" }
  
  # Status values: assigned, active, completed
  validates :status, inclusion: { in: %w[assigned active completed], message: "%{value} is not a valid status" }
  
  # Ensure the assigned user is a student (graders are students)
  validate :user_must_be_student
  
  scope :active, -> { where(status: ['assigned', 'active']) }
  scope :completed, -> { where(status: 'completed') }
  
  def grader
    user
  end
  
  private
  
  def user_must_be_student
    if user && !user.student?
      errors.add(:user, "must be a student to be assigned as a grader")
    end
  end
end
