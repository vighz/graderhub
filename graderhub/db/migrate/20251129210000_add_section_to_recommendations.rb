class AddSectionToRecommendations < ActiveRecord::Migration[7.2]
  def change
    add_column :recommendations, :section, :string
    add_index :recommendations, :section
  end
end
