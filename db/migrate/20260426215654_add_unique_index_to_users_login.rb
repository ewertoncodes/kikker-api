class AddUniqueIndexToUsersLogin < ActiveRecord::Migration[8.1]
  def change
    add_index :users, :login, unique: true
    change_column_null :users, :login, false
  end
end
