class AddFieldsToApplications < ActiveRecord::Migration[7.2]
  def change
    change_table :applications, bulk: true do |t|
      t.integer :available_hours unless column_exists?(:applications, :available_hours)
      t.text :schedule_notes unless column_exists?(:applications, :schedule_notes)
      t.decimal :gpa, precision: 3, scale: 2 unless column_exists?(:applications, :gpa)
      t.text :previous_experience unless column_exists?(:applications, :previous_experience)
      t.string :phone_number unless column_exists?(:applications, :phone_number)
      t.string :term unless column_exists?(:applications, :term)
    end

    # Add indexes if columns exist and index doesn't already
    add_index :applications, :term if column_exists?(:applications, :term) && !index_exists?(:applications, :term)
    if column_exists?(:applications, :user_id) && column_exists?(:applications, :term)
      add_index :applications, %i[user_id term], unique: true, name: 'index_applications_on_user_id_and_term' unless index_exists?(:applications, %i[user_id term])
    end
  end
end
