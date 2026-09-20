# RecommendationsController - Handles instructor recommendation submissions
# Allows instructors to submit recommendations for students (both existing and pending)
class RecommendationsController < ApplicationController
  # Require instructor or admin authentication for all actions
  before_action :require_instructor_or_admin
  before_action :set_recommendation, only: [:show, :destroy]
  
  # GET /recommendations - List all recommendations (filtered by current user if instructor)
  def index
    if current_user.admin?
      # Admins can see all recommendations
      @recommendations = Recommendation.includes(:instructor, :student, :course)
                                      .recent
                                      .page(params[:page]).per(25)
    else
      # Instructors can only see their own recommendations
      @recommendations = Recommendation.includes(:instructor, :student, :course)
                                      .by_instructor(current_user.id)
                                      .recent
                                      .page(params[:page]).per(25)
    end
  end
  
  # GET /recommendations/:id - Show a single recommendation
  def show
    # @recommendation is set by before_action
  end
  
  # GET /recommendations/new - Form for submitting a new recommendation
  def new
    @recommendation = Recommendation.new
    @courses = Course.order(:course_number) # For dropdown in form
  end
  
  # POST /recommendations - Create a new recommendation
  # Handles both existing students and creates pending students if needed
  def create
    @recommendation = Recommendation.new(recommendation_params)
    @recommendation.instructor = current_user
    @courses = Course.order(:course_number) # For re-rendering form on error
    
    # Handle student lookup or creation
    student_email = params[:student_email]&.strip&.downcase
    student_name = params[:student_name]&.strip
    
    if student_email.blank?
      @recommendation.errors.add(:base, "Student email is required")
      render :new, status: :unprocessable_entity
      return
    end
    
    # Validate email format
    unless student_email.match?(/\A[a-zA-Z]+\.\d+@osu\.edu\z/)
      @recommendation.errors.add(:base, "Student email must be in name.#@osu.edu format")
      render :new, status: :unprocessable_entity
      return
    end
    
    begin
      # Find or create the student (creates pending student if doesn't exist)
      student = User.find_or_create_pending_student(student_email, name: student_name)
      @recommendation.student = student
      
      if @recommendation.save
        # Success: redirect to recommendations index with success message
        redirect_to recommendations_path, notice: 'Recommendation was successfully submitted.'
      else
        # Validation errors: re-render form
        render :new, status: :unprocessable_entity
      end
    rescue User::NotAStudentError => e
      # The email belongs to an instructor or admin; leave that account untouched
      @recommendation.errors.add(:base, e.message)
      render :new, status: :unprocessable_entity
    rescue ActiveRecord::RecordInvalid => e
      # Handle errors from student creation
      @recommendation.errors.add(:base, "Error creating student record: #{e.message}")
      render :new, status: :unprocessable_entity
    rescue StandardError => e
      # Handle other errors
      Rails.logger.error "Recommendation creation error: #{e.message}"
      @recommendation.errors.add(:base, "An error occurred: #{e.message}")
      render :new, status: :unprocessable_entity
    end
  end

  # DELETE /recommendations/:id - allow instructors (or admins) to delete a recommendation
  def destroy
    # @recommendation is set by before_action
    unless current_user.admin? || @recommendation.instructor_id == current_user.id
      flash[:alert] = "You can only delete your own recommendations."
      redirect_to recommendations_path
      return
    end

    if @recommendation.destroy
      redirect_to recommendations_path, notice: 'Recommendation was successfully deleted.'
    else
      flash[:alert] = 'Could not delete recommendation.'
      redirect_to recommendation_path(@recommendation)
    end
  end
  
  private
  
  # Private method to find recommendation for show action
  def set_recommendation
    @recommendation = Recommendation.find(params[:id])
    
    # Instructors can only view their own recommendations
    unless current_user.admin? || @recommendation.instructor_id == current_user.id
      flash[:alert] = "You can only view your own recommendations."
      redirect_to recommendations_path
    end
  end
  
  # Private method to define allowed parameters for recommendation creation
  # Implements strong parameters for security
  def recommendation_params
    params.require(:recommendation).permit(:recommendation_type, :message, :course_id, :semester, :section)
  end
end

