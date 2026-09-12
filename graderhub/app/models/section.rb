class Section < ApplicationRecord
  belongs_to :course          # links this section to a Course
  belongs_to :semester        # links this section to a Semester
  has_many :assignments, dependent: :destroy
  has_many :graders, through: :assignments, source: :user

  validates :section_number, presence: true   # must have a section number
  validates :schedule, presence: true         # must have a schedule/time
  validates :graders_required, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :graders_assigned, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  # Scopes for filtering sections
  scope :needing_graders, -> { where("graders_assigned < graders_required") }
  scope :fully_staffed, -> { where("graders_assigned >= graders_required") }

  # Display method for showing in UI
  def display_name
    "#{course.display_name} - Section #{section_number} (#{semester.name})"
  end
  
  # Check if section needs more graders
  def needs_graders?
    graders_assigned < graders_required
  end
  
  # Calculate how many more graders are needed
  def graders_needed
    [graders_required - graders_assigned, 0].max
  end
  
  # Update graders_assigned count based on active assignments
  def update_graders_count!
    update(graders_assigned: assignments.active.count)
  end
end
