class AddStudentInfoToApplications < ActiveRecord::Migration[7.2]
  def change
    add_column :applications, :major, :string
    add_column :applications, :year, :string
    add_column :applications, :student_id, :string
  end
end
