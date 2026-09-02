# Database migration to create the courses table
# This migration defines the database structure for storing course information
# from the OSU Course Catalog API for the CSE Grader Management System
class CreateCourses < ActiveRecord::Migration[7.2]
  def change
    create_table :courses do |t|
      # Basic course identification fields
      t.string :course_number, null: false     # Full course code: "CSE 2221"
      t.string :title, null: false             # Course title: "Software I: Software Components"
      t.text :description                      # Full course description from catalog
      t.integer :credits                       # Number of credit hours (e.g., 3, 4)
      
      # Administrative fields from OSU API
      t.string :campus                         # Campus location: "col" (Columbus), "lim" (Lima), etc.
      t.string :term                           # Academic term: "1244" (Summer 2024), "1252" (Spring 2025)
      t.string :subject, null: false           # Subject code: "CSE", "MATH", etc.
      t.string :catalog_number, null: false    # Numeric course number only: "2221", "3901"
      t.string :class_number                   # Unique OSU class identifier for sections
      t.string :section                        # Section identifier: "001", "002", "H01" (honors)
      t.string :instruction_mode               # Delivery mode: "In Person", "Online", "Hybrid"
      
      # Meeting time and location information
      t.string :start_time                     # Class start time: "09:10", "14:20"
      t.string :end_time                       # Class end time: "10:05", "15:40"
      t.string :days                           # Meeting days: "MWF", "TR", "MW"
      t.string :location                       # Room location: "Dreese Labs 264", "Online"
      t.string :instructor                     # Instructor name(s): "Dr. Smith", "Dr. A, Dr. B"
      
      # Enrollment tracking fields
      t.integer :enrollment_total              # Current number of enrolled students
      t.integer :enrollment_capacity           # Maximum enrollment allowed
      t.integer :waitlist_total                # Current number on waitlist
      t.integer :waitlist_capacity             # Maximum waitlist size

      # Rails standard timestamp fields (created_at, updated_at)
      t.timestamps
    end

    # Database indexes for improved query performance
    # These indexes speed up common search and filter operations
    
    add_index :courses, :subject                    # Fast filtering by department (CSE, MATH, etc.)
    add_index :courses, :catalog_number             # Fast sorting/filtering by course number
    add_index :courses, [:subject, :catalog_number] # Composite index for subject + number queries
    add_index :courses, :course_number              # Fast searching by full course code
  end
end