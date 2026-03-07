# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

User.find_or_create_by!(email: "clinician@demo.local") do |user|
  user.name = "Dr. Priya Shah"
  user.role = :clinician
end

[
  { name: "Jane Doe", email: "jane@demo.local" },
  { name: "Aisha Khan", email: "aisha@demo.local" },
  { name: "Tom Williams", email: "tom@demo.local" },
  { name: "Grace Chen", email: "grace@demo.local" }
].each do |attrs|
  User.find_or_create_by!(email: attrs.fetch(:email)) do |user|
    user.name = attrs.fetch(:name)
    user.role = :patient
  end
end

User.role_patient.order(:id).each_with_index do |patient, index|
  next_appt_at = Time.zone.now.beginning_of_day + (21 + (index * 7)).days + 10.hours

  Appointment.find_or_create_by!(user: patient, starts_at: next_appt_at) do |appt|
    appt.kind = :clinic
    appt.status = :scheduled
    appt.location = "NHS Diabetes Clinic"
    appt.clinician_name = "Diabetes Team"
  end
end

# Demo: show an "eligible for earlier slot" banner for the default-selected patient.
if (patient = User.role_patient.order(:id).first)
  check_in = CheckIn.find_or_initialize_by(user: patient, recorded_on: Date.current)
  check_in.assign_attributes(glucose_mmol_l: 12.8)
  check_in.save!

  SmartScheduling::EarlySlotRequester.call(check_in)
end
