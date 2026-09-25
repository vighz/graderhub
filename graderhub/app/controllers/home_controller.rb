class HomeController < ApplicationController
  def index
    staffing = Section.pluck(:graders_required, :graders_assigned)
    @stats = {
      courses: Course.distinct.count(:course_number),
      sections: staffing.size,
      open_positions: staffing.sum { |required, assigned| [required - assigned, 0].max },
      applications: Application.count
    }

    # Sections with the most open grader positions, used for the live staffing preview
    @preview_sections = Section.includes(:course, :semester)
                               .order(Arel.sql("graders_required - graders_assigned DESC"), :id)
                               .limit(3)

    @latest_application = current_user.applications.order(created_at: :desc).first if current_user&.student?
  end
end
