class CreateAppointments < ActiveRecord::Migration[8.1]
  def change
    create_table :appointments do |t|
      t.references :user, null: false, foreign_key: true
      t.datetime :starts_at, null: false
      t.string :kind, null: false, default: "clinic"
      t.string :status, null: false, default: "scheduled"
      t.string :location
      t.string :clinician_name
      t.text :notes

      t.timestamps
    end

    add_index :appointments, [ :user_id, :starts_at ]
    add_index :appointments, :status
  end
end
