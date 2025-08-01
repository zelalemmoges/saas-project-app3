class AddTemporaryPasswordToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :temporary_password, :boolean, default: false
    add_column :users, :password_created_at, :datetime
  end
end 