class AddUserToArtifacts < ActiveRecord::Migration[8.0]
  def change
    add_reference :artifacts, :user, null: true, foreign_key: true
    
    # Update existing artifacts to assign them to the first admin user
    # This is a temporary solution for existing data
    reversible do |dir|
      dir.up do
        admin_user = User.joins(:organization).where(role: 'admin').first
        if admin_user
          execute "UPDATE artifacts SET user_id = #{admin_user.id} WHERE user_id IS NULL"
        end
      end
    end
  end
end
