class CreateEarlyAppointmentRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :early_appointment_requests do |t|
      t.references :user, null: false, foreign_key: true
      t.references :check_in, null: true, foreign_key: true
      t.datetime :requested_at, null: false
      t.string :status, null: false, default: "requested"
      t.integer :window_days, null: false, default: 14
      t.text :reason
      t.datetime :resolved_at
      t.boolean :requested_by_system, null: false, default: true

      t.timestamps
    end

    add_index :early_appointment_requests, [ :user_id, :status ]
  end
end
