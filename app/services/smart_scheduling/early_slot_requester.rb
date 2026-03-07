module SmartScheduling
  class EarlySlotRequester
    WINDOW_DAYS = 14
    THRESHOLD = 0.4

    def self.call(check_in)
      return unless check_in

      user = check_in.user
      return unless user&.role_patient?

      score = RiskScorer.score(check_in)
      return if score < THRESHOLD

      # Avoid spamming: one open request at a time.
      return if user.early_appointment_requests.open.exists?

      next_appt = user.appointments.upcoming.first
      if next_appt && next_appt.starts_at.to_date <= Date.current + WINDOW_DAYS
        return
      end

      reason = RiskScorer.reason_sentence(check_in).presence ||
        "Recent check-in suggests an earlier review may be helpful."

      user.early_appointment_requests.create!(
        check_in: check_in,
        requested_by_system: true,
        requested_at: Time.current,
        status: :requested,
        window_days: WINDOW_DAYS,
        reason: reason
      )
    end
  end
end

