class User < ApplicationRecord
  # Raised when a recommendation targets an email that belongs to an instructor or admin
  class NotAStudentError < StandardError; end

  # Include default devise modules
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Define roles using enum
  enum role: { student: 0, instructor: 1, admin: 2 }
  
  # Associations
  has_many :applications, dependent: :destroy
  has_many :course_preferences, through: :applications

  # Associations for recommendations
  has_many :recommendations_as_instructor, class_name: 'Recommendation', foreign_key: 'instructor_id', dependent: :destroy
  has_many :recommendations_as_student, class_name: 'Recommendation', foreign_key: 'student_id', dependent: :destroy

  # Validations
  validates :role, presence: true
  validates :email, format: { 
    with: /\A[a-zA-Z]+\.\d+@osu\.edu\z/, 
    message: "must be in name.#@osu.edu format" 
  }

  # Set approval status based on role BEFORE creating the user
  before_validation :set_approval_status, on: :create
  
  # Class method to find or create a pending student for recommendations
  # This allows instructors to submit recommendations for students who haven't logged in yet
  # Creates a minimal student record that will be activated when the student logs in
  def self.find_or_create_pending_student(email, name: nil)
    # Normalize email
    email = email.strip.downcase
    
    # Try to find existing user by email
    user = find_by(email: email)
    
    if user
      # Never change the role of an existing instructor or admin account
      raise NotAStudentError, "#{email} belongs to a staff account and cannot be recommended as a student" unless user.student?

      return user
    end
    
    # Create new pending student record
    # Generate a random password that will be reset when student logs in
    random_password = SecureRandom.hex(16)
    
    create!(
      email: email,
      name: name,
      role: 'student',
      approved: true, # Students are auto-approved
      password: random_password,
      password_confirmation: random_password
    )
  rescue ActiveRecord::RecordInvalid => e
    # If validation fails, try to find again (race condition)
    find_by(email: email) || raise(e)
  end

  # Check if user is active for authentication
  def active_for_authentication?
    super && approved?
  end

  # Custom message for inactive users
  def inactive_message
    approved? ? super : :not_approved
  end

  private

  # Auto-approve students and hold instructors and admins for review, unless approval was
  # set explicitly (seed data, admin tooling). Signup never permits the approved attribute.
  def set_approval_status
    self.approved = student? if approved.nil?
  end
end
