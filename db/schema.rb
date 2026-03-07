# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_03_07_200256) do
  create_table "appointments", force: :cascade do |t|
    t.string "clinician_name"
    t.datetime "created_at", null: false
    t.string "kind", default: "clinic", null: false
    t.string "location"
    t.text "notes"
    t.datetime "rescheduled_at"
    t.datetime "rescheduled_from_at"
    t.datetime "starts_at", null: false
    t.string "status", default: "scheduled", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["status"], name: "index_appointments_on_status"
    t.index ["user_id", "starts_at"], name: "index_appointments_on_user_id_and_starts_at"
    t.index ["user_id"], name: "index_appointments_on_user_id"
  end

  create_table "check_ins", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "diastolic_bp"
    t.decimal "glucose_mmol_l", precision: 4, scale: 1
    t.text "notes"
    t.date "recorded_on", null: false
    t.boolean "symptom_blurred_vision", default: false, null: false
    t.boolean "symptom_chest_pain", default: false, null: false
    t.boolean "symptom_dizziness", default: false, null: false
    t.boolean "symptom_foot_numbness", default: false, null: false
    t.boolean "symptom_shortness_of_breath", default: false, null: false
    t.integer "systolic_bp"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.decimal "weight_kg", precision: 5, scale: 1
    t.index ["user_id", "recorded_on"], name: "index_check_ins_on_user_id_and_recorded_on", unique: true
    t.index ["user_id"], name: "index_check_ins_on_user_id"
  end

  create_table "early_appointment_requests", force: :cascade do |t|
    t.integer "check_in_id"
    t.datetime "created_at", null: false
    t.text "reason"
    t.datetime "requested_at", null: false
    t.boolean "requested_by_system", default: true, null: false
    t.datetime "resolved_at"
    t.string "status", default: "requested", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.integer "window_days", default: 14, null: false
    t.index ["check_in_id"], name: "index_early_appointment_requests_on_check_in_id"
    t.index ["user_id", "status"], name: "index_early_appointment_requests_on_user_id_and_status"
    t.index ["user_id"], name: "index_early_appointment_requests_on_user_id"
  end

  create_table "triage_alerts", force: :cascade do |t|
    t.integer "check_in_id"
    t.datetime "created_at", null: false
    t.datetime "detected_at", null: false
    t.string "kind", null: false
    t.string "recommended_action", default: "review", null: false
    t.datetime "resolved_at"
    t.decimal "risk_score", precision: 3, scale: 2
    t.string "severity", default: "high", null: false
    t.string "status", default: "open", null: false
    t.text "summary", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["check_in_id"], name: "index_triage_alerts_on_check_in_id"
    t.index ["status", "severity"], name: "index_triage_alerts_on_status_and_severity"
    t.index ["user_id", "status"], name: "index_triage_alerts_on_user_id_and_status"
    t.index ["user_id"], name: "index_triage_alerts_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "name", null: false
    t.string "role", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["role"], name: "index_users_on_role"
    t.check_constraint "role IN ('patient', 'clinician')", name: "users_role_check"
  end

  add_foreign_key "appointments", "users"
  add_foreign_key "check_ins", "users"
  add_foreign_key "early_appointment_requests", "check_ins"
  add_foreign_key "early_appointment_requests", "users"
  add_foreign_key "triage_alerts", "check_ins"
  add_foreign_key "triage_alerts", "users"
end
