# Course model - represents individual courses in the CSE department catalog
# This model stores course information fetched from the OSU Course Catalog API
# and provides methods for searching, filtering, and displaying course data
class Course < ApplicationRecord
  # Associations
  has_many :sections, dependent: :destroy
  has_many :course_preferences, dependent: :destroy
  has_many :applications, through: :course_preferences
  has_many :recommendations, dependent: :nullify
  
  # Validations - ensure required data is present before saving to database
  validates :course_number, presence: true    # e.g., "CSE 2221"
  validates :title, presence: true           # e.g., "Software I: Software Components"
  validates :subject, presence: true         # e.g., "CSE"
  validates :catalog_number, presence: true  # e.g., "2221" (numeric part only)

  # Normalize or auto-populate derived fields before validation so forms that
  # submit `subject` + `catalog_number` (but not `course_number`) still save.
  before_validation :ensure_course_number

  def ensure_course_number
    if course_number.blank? && subject.present? && catalog_number.present?
      self.course_number = "#{subject} #{catalog_number}"
    end
  end

  # keep ensure_course_number private only
  private :ensure_course_number

  # Scope for filtering courses by level based on first digit of catalog number
  # Example: by_level('2') returns all 2000-level courses (2221, 2231, etc.)
  scope :by_level, ->(level) { where('catalog_number LIKE ?', "#{level}%") }
  
  # Scope for searching courses by course number or title (case-insensitive)
  # ILIKE provides case-insensitive matching in PostgreSQL/SQLite
  # Example: search('software') matches courses with 'software' in title or number
  scope :search, ->(query) {
    return all if query.blank?
    q = "%#{sanitize_sql_like(query)}%"
    # Use case-insensitive match where supported; fall back to LIKE which works across DBs
    if connection.adapter_name.downcase.include?('postgresql')
      where('course_number ILIKE :q OR title ILIKE :q', q: q)
    else
      where('course_number LIKE :q OR title LIKE :q', q: q)
    end
  }

  # Class method to get all unique course levels available in the database
  # Returns sorted array of first digits (e.g., ['1', '2', '3', '4', '5'])
  # Used for populating level filter dropdown in the UI
  def self.course_levels
    distinct.pluck(:catalog_number).map { |num| num[0] }.uniq.sort
  end

  # Instance method to get the course level (first digit of catalog number)
  # Returns: '1' for 1000-level, '2' for 2000-level, etc.
  # Used for categorizing and filtering courses by academic level
  def course_level
    catalog_number.to_s[0] if catalog_number
  end

  # Instance method to format course for display in UI
  # Returns: "CSE 2221: Software I: Software Components"
  # Combines subject, catalog number, and title in standard academic format
  def display_name
    "#{subject} #{catalog_number}: #{title}"
  end

  # Instance method to check if this is a Computer Science & Engineering course
  # Returns: true if subject is 'CSE' (case-insensitive), false otherwise
  # Used to keep the catalog scoped to CSE courses
  def cse_course?
    subject&.upcase == 'CSE'
  end
end