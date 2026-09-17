# ApplicationsController - Handles grading position applications
# Students can submit and manage their grading applications
# Admins and instructors can view all applications and approve/reject them
class ApplicationsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_application, only: [:show, :edit, :update, :destroy, :approve, :reject]
  before_action :authorize_student_or_admin, only: [:new, :create]
  before_action :authorize_viewer, only: [:show]
  before_action :authorize_owner_or_admin, only: [:edit, :update, :destroy]
  before_action :authorize_reviewer, only: [:approve, :reject]
  
  # GET /applications
  # Students see their own applications, admins and instructors see all
  def index
    if current_user.admin? || current_user.instructor?
      @applications = Application.includes(:user, :course_preferences => :course).recent
      @applications = @applications.where(status: params[:status]) if params[:status].present?
      @applications = @applications.page(params[:page]).per(25)
      @pending_count = Application.pending.count
      @approved_count = Application.approved.count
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
    # Get unique courses by course_number to avoid duplicates from multiple semesters
    @available_courses = Course.where(subject: 'CSE')
                               .select('DISTINCT course_number, catalog_number, title, subject, id')
                               .group(:course_number)
                               .order(:catalog_number)
  end
  
  # GET /applications/1/edit
  # Form to edit an existing application
  def edit
    # Get unique courses by course_number to avoid duplicates from multiple semesters
    @available_courses = Course.where(subject: 'CSE')
                               .select('DISTINCT course_number, catalog_number, title, subject, id')
                               .group(:course_number)
                               .order(:catalog_number)
  end
  
  # POST /applications
  # Create a new application with course preferences
  def create
    @application = current_user.applications.build(application_params)
    
    if @application.save
      # Create course preferences if provided
      if params[:course_preferences].present?
        create_course_preferences
      end
      
      redirect_to @application, notice: 'Application was successfully submitted.'
    else
      @available_courses = Course.where(subject: 'CSE').order(:catalog_number)
      render :new, status: :unprocessable_entity
    end
  end
  
  # PATCH/PUT /applications/1
  # Update an existing application
  def update
    if @application.update(application_params)
      # Update course preferences if provided
      if params[:course_preferences].present?
        update_course_preferences
      end
      
      redirect_to @application, notice: 'Application was successfully updated.'
    else
      @available_courses = Course.where(subject: 'CSE').order(:catalog_number)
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
    if @application.approve!
      redirect_to applications_path, notice: "Application for #{@application.user.name} has been approved."
    else
      redirect_to applications_path, alert: "Unable to approve application."
    end
  end
  
  # PATCH /applications/1/reject (Admin and Instructor only)
  def reject
    if @application.reject!
      redirect_to applications_path, notice: "Application for #{@application.user.name} has been rejected."
    else
      redirect_to applications_path, alert: "Unable to reject application."
    end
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
  
  # Create course preferences from form data
  def create_course_preferences
    return unless params[:course_preferences].present?
    
    params[:course_preferences].each do |pref_data|
      next if pref_data[:course_id].blank? || pref_data[:course_id].empty?
      
      @application.course_preferences.create(
        course_id: pref_data[:course_id],
        preference_rank: pref_data[:preference_rank],
        interest_level: pref_data[:interest_level] || 'medium',
        notes: pref_data[:notes]
      )
    end
  end
  
  # Update course preferences from form data
  def update_course_preferences
    # Remove existing preferences
    @application.course_preferences.destroy_all
    
    # Create new preferences
    create_course_preferences
  end
end
