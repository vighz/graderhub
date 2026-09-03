# CoursesController - Main controller for course catalog functionality
# Handles all CRUD operations for courses and implements search/filtering features
class CoursesController < ApplicationController
  # Before action to find course for actions that need a specific course
  # Only runs for show, edit, update, and destroy actions
  before_action :set_course, only: [:show, :edit, :update, :destroy]
  before_action :require_admin, only: [:new, :create, :edit, :update, :destroy, :reload_from_api]
  
  # GET /courses - Main courses catalog page with browsing functionality
  # This action implements the core browsing features:
  # - Search by course number or title
  # - Filter by course level (1xxx, 2xxx, etc.)
  # - Sort by different criteria
  def index
    # Start with all courses in the database
    @courses = Course.all
    
    # Apply search filter if search parameter is present
    # Uses the search scope defined in Course model for case-insensitive search
    if params[:search].present?
      @courses = @courses.search(params[:search])
    end
    
    # Apply level filter if level parameter is present
    # Filters courses by first digit of catalog number (1xxx, 2xxx, etc.)
    if params[:level].present?
      @courses = @courses.by_level(params[:level])
    end
    
    # Apply sorting based on sort parameter
    # Default sort is by subject then catalog number for consistent ordering
    case params[:sort]
    when 'title'
      @courses = @courses.order(:title)           # Alphabetical by course title
    when 'course_number'
      @courses = @courses.order(:course_number)   # By full course number
    when 'level'
      @courses = @courses.order(:catalog_number)  # By catalog number (numeric)
    else
      # Default sorting: subject first (CSE), then by catalog number
      @courses = @courses.order(:subject, :catalog_number)
    end
    
    # Get available course levels for filter dropdown
    # Used to populate the level filter dropdown in the view
    # Apply pagination (25 courses per page)
    @courses = @courses.page(params[:page]).per(25)
    
    @course_levels = Course.course_levels
  end

  # GET /courses/1 - Show detailed view of a specific course
  # Displays all information about a single course including sections
  def show
    # @course is set by before_action :set_course
    # View will display course details and any associated sections
  end

  # GET /courses/new - Form for creating a new course (Admin only)
  # Creates a new empty Course object for the form
  def new
    @course = Course.new
  end

  # GET /courses/1/edit - Form for editing an existing course (Admin only)
  # Uses @course set by before_action for editing
  def edit
    # @course is set by before_action :set_course
    # View will pre-populate form with existing course data
  end

  # POST /courses - Create a new course (Admin only)
  # Processes form submission from new course page
  def create
    # Create new Course with parameters from form
    @course = Course.new(course_params)

    if @course.save
      # Success: redirect to the course show page with success message
      redirect_to @course, notice: 'Course was successfully created.'
    else
      # Failure: re-render the new form with validation errors
      render :new
    end
  end

  # PATCH/PUT /courses/1 - Update an existing course (Admin only)
  # Processes form submission from edit course page
  def update
    # Attempt to update the course with new parameters
    if @course.update(course_params)
      # Success: redirect to the course show page with success message
      redirect_to @course, notice: 'Course was successfully updated.'
    else
      # Failure: re-render the edit form with validation errors
      render :edit
    end
  end

  # DELETE /courses/1 - Delete a course (Admin only)
  # Removes a course from the database
  def destroy
    # Delete the course (will also delete associated sections due to dependent: :destroy)
    @course.destroy
    # Redirect to courses index with success message
    redirect_to courses_url, notice: 'Course was successfully deleted.'
  end

  # POST /courses/reload - Reload course catalog from OSU API (Admin only)
  # Replaces the local catalog with the latest data for the selected campus and term
  # Fetches fresh course data from OSU Course Catalog API
  def reload_from_api
    # This action should only be accessible by admins
    # TODO: Add proper authentication check when user system is implemented
    # For now, this is accessible to all users but should be restricted in production
    begin
      campus = params[:campus] || 'col'
      term = params[:term] || '1258'
      # Call the OsuApiService to fetch and save fresh course data
      # This will clear existing courses and reload from the API
      count = OsuApiService.reload_courses(campus: campus, term: term)
      # Success: redirect to courses index with success message
      redirect_to courses_path, notice: "Successfully reloaded #{count} courses from OSU API."
    rescue StandardError => e
      # Error handling: catch any errors from API service and display to user
      # Common errors: API unavailable, network issues, invalid API response
      Rails.logger.error "Course reload failed: #{e.message}"
      redirect_to courses_path, alert: "Error reloading courses: #{e.message}"
    end
  end

  private

  # Private method to find and set @course for actions that need it
  # Called by before_action for show, edit, update, destroy
  def set_course
    @course = Course.find(params[:id])
  end

  # Private method to define allowed parameters for course creation/updating
  # This implements strong parameters for security - only these fields can be mass-assigned
  # Includes all course attributes that may come from forms or API data
  def course_params
    params.require(:course).permit(:course_number, :title, :description, :credits, 
                                   :campus, :term, :subject, :catalog_number, 
                                   :class_number, :section, :instruction_mode, 
                                   :start_time, :end_time, :days, :location, 
                                   :instructor, :enrollment_total, :enrollment_capacity, 
                                   :waitlist_total, :waitlist_capacity)
  end
end