class SchedulingHubController < ApplicationController
  include PatientSelection

  before_action :set_patient

  def show
    @patients = patients_for_picker
    @appointments = @patient ? @patient.appointments.upcoming.limit(10) : Appointment.none
    @next_appointment = @appointments.first
    @offer_request = @patient ? @patient.early_appointment_requests.status_offered.order(requested_at: :desc).first : nil
    @latest_check_in = @patient ? @patient.check_ins.order(recorded_on: :desc).first : nil
  end
end
