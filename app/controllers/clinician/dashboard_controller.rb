module Clinician
  class DashboardController < BaseController
    def show
      open_alerts =
        TriageAlert
          .open_only
          .includes(:user, :check_in)
          .open_first

      @critical_alerts = open_alerts.select(&:severity_critical?)
      @high_alerts = open_alerts.select(&:severity_high?)
      @optimisation_alerts = open_alerts.select { |a| a.recommended_action == "cancel_appointment" }

      @critical_count = @critical_alerts.size
      @high_count = @high_alerts.size
      @open_count = open_alerts.size

      patient_ids = open_alerts.map(&:user_id).uniq
      @next_appointment_by_user_id =
        if patient_ids.any?
          Appointment
            .status_scheduled
            .where(user_id: patient_ids)
            .where(starts_at: Time.current..)
            .order(:starts_at)
            .group_by(&:user_id)
            .transform_values(&:first)
        else
          {}
        end
    end

    def run_triage
      ::SmartScheduling::TriageRunner.run!
      redirect_to clinician_dashboard_path, notice: "Triage refreshed."
    end
  end
end
