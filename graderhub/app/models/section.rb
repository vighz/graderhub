class Section < ApplicationRecord
  belongs_to :course          # links this section to a Course
  belongs_to :semester        # links this section to a Semester

  validates :section_number, presence: true   # must have a section number
  validates :schedule, presence: true         # must have a schedule/time

  # Display method for showing in UI
  def display_name
    "#{course.display_name} - Section #{section_number} (#{semester.name})"
  end
end
