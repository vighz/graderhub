class CreateAssignments < ActiveRecord::Migration[7.2]
  def change
    create_table :assignments do |t|
      t.references :section, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :status, default: 'assigned', null: false
      t.text :notes

      t.timestamps
    end
    
    add_index :assignments, [:section_id, :user_id], unique: true
  end
end
