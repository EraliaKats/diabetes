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
  { name: "Grace Chen", email: "grace@demo.local" },
  { name: "Sam Patel", email: "sam@demo.local" }
].each do |attrs|
  User.find_or_create_by!(email: attrs.fetch(:email)) do |user|
    user.name = attrs.fetch(:name)
    user.role = :patient
  end
end

User.role_patient.order(:id).each do |patient|
  days_from_now =
    case patient.email
    when "jane@demo.local" then 30
    when "aisha@demo.local" then 7
    when "tom@demo.local" then 21
    when "sam@demo.local" then 10 # Stable check-in + appt within 14 days => Schedule optimisation
    else 42
    end

  next_appt_at = Time.zone.now.beginning_of_day + days_from_now.days + 10.hours

  appt = patient.appointments.status_scheduled.where(starts_at: Time.current..).order(:starts_at).first
  appt ||= patient.appointments.new

  appt.assign_attributes(
    starts_at: next_appt_at,
    kind: :clinic,
    status: :scheduled,
    location: "NHS Diabetes Clinic",
    clinician_name: "Diabetes Team"
  )
  appt.save!
end

# Demo check-ins that generate clinician-side triage alerts.
if (aisha = User.find_by(email: "aisha@demo.local"))
  CheckIn.find_or_initialize_by(user: aisha, recorded_on: Date.current - 1).update!(
    glucose_mmol_l: 15.9,
    symptom_foot_numbness: false,
    symptom_dizziness: false,
    symptom_blurred_vision: false,
    symptom_chest_pain: false,
    symptom_shortness_of_breath: false
  )
  CheckIn.find_or_initialize_by(user: aisha, recorded_on: Date.current).update!(
    glucose_mmol_l: 16.2,
    symptom_foot_numbness: false,
    symptom_dizziness: false,
    symptom_blurred_vision: false,
    symptom_chest_pain: false,
    symptom_shortness_of_breath: false
  )
end

if (tom = User.find_by(email: "tom@demo.local"))
  CheckIn.find_or_initialize_by(user: tom, recorded_on: Date.current).update!(
    glucose_mmol_l: 6.1,
    symptom_foot_numbness: false,
    symptom_dizziness: false,
    symptom_blurred_vision: false,
    symptom_chest_pain: false,
    symptom_shortness_of_breath: false
  )
end

if (grace = User.find_by(email: "grace@demo.local"))
  CheckIn.find_or_initialize_by(user: grace, recorded_on: Date.current).update!(
    glucose_mmol_l: 13.2,
    symptom_foot_numbness: false,
    symptom_dizziness: true,
    symptom_blurred_vision: false,
    symptom_chest_pain: false,
    symptom_shortness_of_breath: false
  )
end

if (sam = User.find_by(email: "sam@demo.local"))
  CheckIn.find_or_initialize_by(user: sam, recorded_on: Date.current).update!(
    glucose_mmol_l: 5.7,
    symptom_foot_numbness: false,
    symptom_dizziness: false,
    symptom_blurred_vision: false,
    symptom_chest_pain: false,
    symptom_shortness_of_breath: false,
    notes: "Feeling well. No issues today."
  )
end

if (jane = User.find_by(email: "jane@demo.local"))
  CheckIn.find_or_initialize_by(user: jane, recorded_on: Date.current).update!(
    glucose_mmol_l: 2.9,
    symptom_foot_numbness: false,
    symptom_dizziness: false,
    symptom_blurred_vision: false,
    symptom_chest_pain: false,
    symptom_shortness_of_breath: false
  )
end

::SmartScheduling::TriageRunner.run!
