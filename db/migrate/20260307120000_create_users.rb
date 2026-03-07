class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :role, null: false

      t.timestamps

      t.check_constraint "role IN ('patient', 'clinician')", name: "users_role_check"
    end

    add_index :users, :email, unique: true
    add_index :users, :role
  end
end

