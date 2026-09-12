class AddGraderFieldsToSections < ActiveRecord::Migration[7.2]
  def change
    add_column :sections, :graders_required, :integer, default: 1, null: false
    add_column :sections, :graders_assigned, :integer, default: 0, null: false
  end
end
