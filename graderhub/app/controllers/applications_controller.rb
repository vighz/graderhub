# ApplicationsController - Handles grading position applications
# Students can submit and manage their grading applications
# Admins and instructors can view all applications and approve/reject them
class ApplicationsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_application, only: [:show, :edit, :update, :destroy, :approve, :reject, :reopen]
  before_action :authorize_student_or_admin, only: [:new, :create]
  before_action :authorize_viewer, only: [:show]
  before_action :authorize_owner_or_admin, only: [:edit, :update, :destroy]
  before_action :authorize_reviewer, only: [:approve, :reject, :reopen]
  
  # GET /applications
  # Students see their own applications, admins and instructors see all
  def index
    if current_user.admin? || current_user.instructor?
      @applications = Application.includes(:user, :course_preferences => :course).recent
      @applications = @applications.where(status: params[:status]) if params[:status].present?
      @applications = @applications.page(params[:page]).per(25)
      @counts = status_counts
    else
      @applications = current_user.applications.includes(:course_preferences => :course).recent.page(params[:page]).per(25)
    end
  end
  
  # GET /applications/1
  # Show application details with course preferences
  def show
    @course_preferences = @application.course_preferences.includes(:course).order(:preference_rank)
  end
  
  # GET /applications/new
  # Form to create a new application (students only)
  def new
    term = params[:term] || '1258'  # Default to current term
    
    # Check if user already has an application for this term
    existing_app = current_user.applications.find_by(term: term)
    if existing_app
      redirect_to applications_path, 
                  alert: "You have already submitted an application for this semester."
      return
    end
    
    @application = current_user.applications.build
    @application.term = term
    load_form_data
  end
  
  # GET /applications/1/edit
  # Form to edit an existing application
  def edit
    load_form_data
  end
  
  # POST /applications
  # Create a new application with course preferences
  def create
    @application = current_user.applications.build(application_params)

    if save_with_preferences { @application.save }
      redirect_to @application, notice: 'Application was successfully submitted.'
    else
      load_form_data(from_params: true)
      render :new, status: :unprocessable_entity
    end
  end
  
  # PATCH/PUT /applications/1
  # Update an existing application
  def update
    if save_with_preferences { @application.update(application_params) }
      redirect_to @application, notice: 'Application was successfully updated.'
    else
      load_form_data(from_params: true)
      render :edit, status: :unprocessable_entity
    end
  end
  
  # DELETE /applications/1
  # Delete an application
  def destroy
    @application.destroy
    redirect_to applications_url, notice: 'Application was successfully deleted.'
  end
  
  # PATCH /applications/1/approve (Admin and Instructor only)
  def approve
    decide(:approve!, "Approved #{applicant_name}'s application.")
  end

  # PATCH /applications/1/reject (Admin and Instructor only)
  def reject
    decide(:reject!, "Rejected #{applicant_name}'s application.")
  end

  # PATCH /applications/1/reopen (Admin and Instructor only), used by the Undo action
  def reopen
    decide(:reopen!, "Moved #{applicant_name}'s application back to pending.", undoable: false)
  end
  
  private
  
  def set_application
    @application = Application.find(params[:id])
  end
  
  def application_params
    params.require(:application).permit(
      :available_hours, :schedule_notes, :gpa, :previous_experience, 
      :qualifications, :phone_number, :term, :major, :year, :student_id
    )
  end
  
  def authorize_student_or_admin
    unless current_user.student? || current_user.admin?
      redirect_to root_path, alert: "Only students can submit applications."
    end
  end
  
  def authorize_owner_or_admin
    unless @application.user == current_user || current_user.admin?
      redirect_to root_path, alert: "You are not authorized to perform this action."
    end
  end
  
  # Applicants can see their own application; staff can see all of them
  def authorize_viewer
    return if @application.user == current_user || staff?

    redirect_to applications_path, alert: "You are not authorized to view that application."
  end

  # Only staff may change an application's status. Running this as a before_action
  # halts the request, so a student can never reach approve!/reject!
  def authorize_reviewer
    return if staff?

    redirect_to applications_path, alert: "Only administrators and instructors can perform this action."
  end

  def staff?
    current_user.admin? || current_user.instructor?
  end

  # Applies a status change. Turbo Stream requests update the row, the tab counts and show an
  # undo toast in place; plain HTML requests (and the details page) redirect as before.
  def decide(transition, message, undoable: true)
    unless @application.public_send(transition)
      return redirect_to(applications_path, alert: "Unable to update that application.")
    end
    return redirect_to(@application, notice: message) if params[:return_to] == "show"

    respond_to do |format|
      format.turbo_stream do
        @message = message
        @undoable = undoable
        @status_filter = params[:status].presence
        @counts = status_counts
        render :decision
      end
      format.html { redirect_to applications_path(status: params[:status].presence), notice: message }
    end
  end

  def applicant_name
    @application.user.name.presence || @application.user.email
  end

  def status_counts
    Application.group(:status).count.tap { |counts| counts.default = 0 }
  end
  
  # Saves the application and its ranked course preferences together. If any preference is
  # invalid (for example the same course picked twice) nothing is saved and the error is shown.
  def save_with_preferences
    saved = ActiveRecord::Base.transaction do
      raise ActiveRecord::Rollback unless yield

      if params.key?(:course_preferences)
        @application.course_preferences.destroy_all
        submitted_preferences.each do |attrs|
          preference = @application.course_preferences.build(attrs)
          next if preference.save

          @application.errors.add(:base, "Course choice #{attrs[:preference_rank]}: #{preference.errors.full_messages.to_sentence}")
          raise ActiveRecord::Rollback
        end
      end
      true
    end
    saved || false
  end

  # Course preference rows from the form, skipping slots left blank. Ranks are renumbered
  # 1..n in the submitted order so empty slots never leave gaps.
  def submitted_preferences
    rows = Array(params[:course_preferences]).each_with_index.filter_map do |pref, index|
      next if pref[:course_id].blank?

      {
        course_id: pref[:course_id],
        preference_rank: pref[:preference_rank].presence&.to_i || index + 1,
        interest_level: pref[:interest_level].presence || 'medium',
        notes: pref[:notes]
      }
    end
    rows.sort_by { |row| row[:preference_rank] }.each_with_index.map { |row, index| row.merge(preference_rank: index + 1) }
  end

  def load_form_data(from_params: false)
    @available_courses = available_courses
    @preferences_by_rank =
      if from_params
        submitted_preferences.to_h { |attrs| [attrs[:preference_rank].to_i, CoursePreference.new(attrs)] }
      else
        @application.course_preferences.includes(:course).index_by(&:preference_rank)
      end
  end

  # One entry per CSE course, even when the catalog holds a row for every section
  def available_courses
    Course.where(subject: 'CSE')
          .select('MIN(id) AS id, course_number, catalog_number, title, subject')
          .group(:course_number, :catalog_number, :title, :subject)
          .order(:catalog_number)
  end
end
