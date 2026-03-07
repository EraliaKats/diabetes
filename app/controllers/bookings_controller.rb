require "uri"

class BookingsController < ApplicationController
  include PatientSelection

  before_action :set_patient

  def early
    if @patient.nil? || @patient.early_appointment_requests.status_offered.none?
      redirect_to scheduling_hub_path(patient_id: @patient&.id), alert: "No earlier appointment offer is available right now."
      return
    end

    base = ENV["CALENDLY_EARLY_APPOINTMENT_URL"].to_s.strip
    if base.blank?
      redirect_to scheduling_hub_path(patient_id: @patient&.id), alert: "Booking link not configured."
      return
    end

    uri = URI.parse(base)
    params_hash = Rack::Utils.parse_nested_query(uri.query.to_s)

    if @patient
      # Calendly supports prefill via query params like `name` and `email`.
      params_hash["name"] ||= @patient.name
      params_hash["email"] ||= @patient.email
    end

    uri.query = params_hash.compact.to_query.presence
    redirect_to uri.to_s, allow_other_host: true
  rescue URI::InvalidURIError
    redirect_to scheduling_hub_path(patient_id: @patient&.id), alert: "Booking link is invalid."
  end
end
