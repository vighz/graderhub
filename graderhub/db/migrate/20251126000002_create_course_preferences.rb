# Database migration to create the course_preferences table
# This migration defines the join table between applications and courses
# Stores student preferences for which courses they want to grade, ranked by priority
class CreateCoursePreferences < ActiveRecord::Migration[7.2]
  def change
    create_table :course_preferences do |t|
      # Foreign keys
      t.references :application, null: false, foreign_key: true
      t.references :course, null: false, foreign_key: true
      
      # Preference ranking (1 = most preferred, higher numbers = less preferred)
      t.integer :preference_rank, null: false
      
      # Interest level for this course
      t.string :interest_level, default: 'medium', null: false  # high, medium, low
      
      # Optional notes about why interested in this course
      t.text :notes
      
      # Rails standard timestamp fields
      t.timestamps
    end

    # Database indexes for improved query performance
    add_index :course_preferences, [:application_id, :course_id], unique: true, name: 'index_prefs_on_app_and_course'
    add_index :course_preferences, :preference_rank
  end
end
