class CreateOrganizations < ActiveRecord::Migration[8.0]
  def change
    create_table :organizations do |t|
      t.string :name, null: false
      t.integer :plan, default: 0, null: false
      t.string :email, null: false

      t.timestamps
    end
    
    add_index :organizations, :name, unique: true
    add_index :organizations, :email, unique: true
  end
end
