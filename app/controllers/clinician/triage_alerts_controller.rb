module Clinician
  class TriageAlertsController < BaseController
    def offer_earlier_slot
      alert = TriageAlert.status_open.find(params[:id])
      patient = alert.user

      latest_check_in = alert.check_in || patient.check_ins.order(recorded_on: :desc).first

      request = patient.early_appointment_requests.open.order(requested_at: :desc).first
      request ||= patient.early_appointment_requests.new

      request.assign_attributes(
        check_in: latest_check_in,
        requested_by_system: false,
        requested_at: Time.current,
        status: :offered,
        window_days: 14,
        reason: "Clinician offered an earlier appointment booking link."
      )
      request.user = patient
      request.save!

      alert.update!(status: :resolved, resolved_at: Time.current)

      redirect_to clinician_dashboard_path, notice: "Earlier booking link offered to #{patient.name}."
    end

    def cancel_next_appointment
      alert = TriageAlert.status_open.find(params[:id])
      patient = alert.user

      appt = patient.appointments.upcoming.first
      if appt.nil?
        redirect_to clinician_dashboard_path, alert: "No upcoming appointment found for #{patient.name}."
        return
      end

      appt.update!(
        status: :cancelled,
        notes: [ appt.notes.presence, "Cancelled via clinician triage dashboard at #{Time.current.strftime('%Y-%m-%d %H:%M')}." ].compact.join("\n")
      )

      alert.update!(status: :resolved, resolved_at: Time.current)

      redirect_to clinician_dashboard_path, notice: "Cancelled next appointment for #{patient.name}."
    end

    def resolve
      alert = TriageAlert.status_open.find(params[:id])
      alert.update!(status: :resolved, resolved_at: Time.current)
      redirect_to clinician_dashboard_path, notice: "Alert resolved."
    end

    def dismiss
      alert = TriageAlert.status_open.find(params[:id])
      alert.update!(status: :dismissed, resolved_at: Time.current)
      redirect_to clinician_dashboard_path, notice: "Alert dismissed."
    end
  end
end
