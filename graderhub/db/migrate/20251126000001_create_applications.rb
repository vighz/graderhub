# Database migration to create the applications table
# This migration defines the database structure for storing grading position applications
# Applications are submitted by students interested in becoming graders for CSE courses
class CreateApplications < ActiveRecord::Migration[7.2]
  def change
    create_table :applications do |t|
      # Foreign key to users table - which student is applying
      t.references :user, null: false, foreign_key: true
      
      # Application status tracking
      t.string :status, default: 'pending', null: false  # pending, approved, rejected
      
      # Availability information
      t.integer :available_hours, null: false            # Hours per week available for grading
      t.text :schedule_notes                             # Additional schedule information
      
      # Qualification information
      t.decimal :gpa, precision: 3, scale: 2            # GPA (0.00 to 4.00)
      t.text :previous_experience                        # Previous grading/TA experience
      t.text :qualifications                             # Additional qualifications or notes
      
      # Contact preferences
      t.string :phone_number                             # Optional contact phone
      
      # Term information
      t.string :term                                     # Which term applying for (e.g., "1258" for Autumn 2025)
      
      # Rails standard timestamp fields
      t.timestamps
    end

    # Database indexes for improved query performance
    add_index :applications, :status                      # Fast filtering by application status
    add_index :applications, :term                        # Fast filtering by term
    add_index :applications, [:user_id, :term], unique: true  # Ensure one application per user per term
  end
end
