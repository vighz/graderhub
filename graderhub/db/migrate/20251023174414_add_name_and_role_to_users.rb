class AddNameAndRoleToUsers < ActiveRecord::Migration[7.2]
  def change
    # Add user's full name. 
    # so only add the name column here to avoid duplicate-column errors.
    add_column :users, :name, :string
  end
end
