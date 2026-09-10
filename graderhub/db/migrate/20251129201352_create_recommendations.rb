class CreateRecommendations < ActiveRecord::Migration[7.2]
  def change
    create_table :recommendations do |t|
      # Type of recommendation: general_endorsement or specific_request
      t.integer :recommendation_type, null: false
      
      # References to users (instructor and student)
      t.references :instructor, null: false, foreign_key: { to_table: :users }
      t.references :student, null: false, foreign_key: { to_table: :users }
      
      # Optional course reference for specific requests
      t.references :course, null: true, foreign_key: true
      
      # Message/notes from instructor
      t.text :message
      
      # Optional semester/term for specific requests
      t.string :semester
      
      # Status tracking (pending, active, fulfilled, etc.)
      t.integer :status, default: 0
      
      t.timestamps null: false
    end
    
    # Indexes for efficient queries
    # Note: instructor_id and student_id indexes are automatically created by t.references
    add_index :recommendations, :recommendation_type
    add_index :recommendations, :status
  end
end

