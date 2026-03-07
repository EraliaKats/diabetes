module SmartScheduling
  class TriageRunner
    def self.run!(patients: User.role_patient)
      patients.find_each do |patient|
        run_for_patient!(patient)
      end
    end

    def self.run_for_patient!(patient)
      alerts = TriageEvaluator.evaluate(patient)
      return if alerts.empty?

      alerts.each do |attrs|
        upsert_open_alert!(patient, attrs)
      end
    end

    def self.upsert_open_alert!(patient, attrs)
      kind = attrs.fetch(:kind)

      alert = patient.triage_alerts.status_open.find_or_initialize_by(kind: kind)
      alert.assign_attributes(
        status: :open,
        severity: attrs.fetch(:severity),
        recommended_action: attrs.fetch(:recommended_action),
        risk_score: attrs[:risk_score],
        summary: attrs.fetch(:summary),
        detected_at: attrs.fetch(:detected_at),
        check_in: attrs[:check_in]
      )
      alert.save!
    end
  end
end
