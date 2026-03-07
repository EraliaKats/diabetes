class AddRescheduleFieldsToAppointments < ActiveRecord::Migration[8.1]
  def change
    add_column :appointments, :rescheduled_from_at, :datetime
    add_column :appointments, :rescheduled_at, :datetime
  end
end
