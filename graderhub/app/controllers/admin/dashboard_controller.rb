module Admin
  class DashboardController < ApplicationController
    before_action :authenticate_user!
    before_action :require_admin!

    def index
      # Summary counts for the dashboard stat cards
      @stats = {
        total_sections:           Section.count,
        sections_needing_graders: calculate_sections_needing_graders,
        total_applications:       Application.count,
        pending_applications:     Application.where(status: 'pending').count,
        approved_applications:    Application.where(status: 'approved').count,
        total_recommendations:    Recommendation.count,
        total_courses:            Course.count
      }

      # Recent applications for display
      @recent_applications = Application
        .includes(:user, :course_preferences)
        .order(created_at: :desc)
        .limit(10)

      # Sections data
      @sections = Section
        .includes(:course, :semester)
        .order('semesters.start_date DESC, sections.section_number ASC')
        .limit(20)

      # Recent recommendations
      @recent_recommendations = Recommendation
        .includes(:instructor, :student, :course)
        .order(created_at: :desc)
        .limit(10)
      
      # Data for section creation form
      @courses = Course.select(:id, :subject, :catalog_number, :title)
                       .group(:subject, :catalog_number, :title)
                       .order(:subject, :catalog_number)
      @semesters = Semester.order(start_date: :desc)
    end

    def create_section
      @section = Section.new(section_params)
      
      if @section.save
        redirect_to admin_dashboard_path, notice: 'Section created successfully!'
      else
        redirect_to admin_dashboard_path, alert: "Error creating section: #{@section.errors.full_messages.join(', ')}"
      end
    end

    def delete_section
      @section = Section.find(params[:id])
      if @section.destroy
        redirect_to admin_dashboard_path, notice: 'Staffing request cancelled successfully.'
      else
        redirect_to admin_dashboard_path, alert: "Unable to cancel request: #{@section.errors.full_messages.join(', ')}"
      end
    end

    # PATCH /admin/sections/:id/update_graders_required (JSON, used by the inline editor)
    def update_graders_required
      @section = Section.find(params[:id])
      if @section.update(graders_required: params[:graders_required])
        render json: { success: true, message: 'Graders required updated successfully' }
      else
        render json: { success: false, errors: @section.errors.full_messages }, status: :unprocessable_entity
      end
    end

    private

    def require_admin!
      unless current_user&.admin?
        redirect_to root_path, alert: "Access denied. Admin privileges required."
      end
    end

    def calculate_sections_needing_graders
      Section.needing_graders.count
    end
    
    def section_params
      params.require(:section).permit(:course_id, :semester_id, :section_number, :schedule, :graders_required)
    end
  end
end
