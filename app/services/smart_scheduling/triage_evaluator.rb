module SmartScheduling
  class TriageEvaluator
    EXTREME_HYPER_THRESHOLD = 15.0
    EXTREME_HYPO_THRESHOLD = 3.0

    EARLY_SLOT_THRESHOLD = 0.4
    EARLY_SLOT_WINDOW_DAYS = 14

    # Returns an array of hashes suitable for creating/updating TriageAlert rows.
    def self.evaluate(patient)
      return [] unless patient&.role_patient?

      recent_check_ins = patient.check_ins.order(recorded_on: :desc).limit(3).to_a
      latest = recent_check_ins.first
      return [] unless latest

      detected_at = Time.current
      alerts = []

      score = RiskScorer.score(latest)
      reason_sentence = RiskScorer.reason_sentence(latest)

      if latest.symptom_chest_pain? || latest.symptom_shortness_of_breath?
        alerts << {
          kind: "critical_symptoms",
          severity: "critical",
          recommended_action: "offer_earlier_slot",
          risk_score: score,
          summary: "Critical symptoms reported (chest pain/shortness of breath). Urgent review recommended.",
          check_in: latest,
          detected_at: detected_at
        }
      end

      if consecutive_extreme_hyperglycemia?(recent_check_ins)
        a = recent_check_ins[0]
        b = recent_check_ins[1]
        alerts << {
          kind: "consecutive_extreme_hyperglycemia",
          severity: "critical",
          recommended_action: "offer_earlier_slot",
          risk_score: [ score, 0.8 ].max,
          summary: "2 consecutive days of very high glucose (>= #{EXTREME_HYPER_THRESHOLD} mmol/L): #{a.glucose_mmol_l} then #{b.glucose_mmol_l}.",
          check_in: latest,
          detected_at: detected_at
        }
      end

      glucose = latest.glucose_mmol_l&.to_f
      if glucose && glucose <= EXTREME_HYPO_THRESHOLD
        alerts << {
          kind: "extreme_hypoglycemia",
          severity: "critical",
          recommended_action: "offer_earlier_slot",
          risk_score: [ score, 0.8 ].max,
          summary: "Very low glucose recorded (<= #{EXTREME_HYPO_THRESHOLD} mmol/L): #{latest.glucose_mmol_l}.",
          check_in: latest,
          detected_at: detected_at
        }
      end

      if alerts.empty? && score >= EARLY_SLOT_THRESHOLD
        alerts << {
          kind: "elevated_risk",
          severity: "high",
          recommended_action: "offer_earlier_slot",
          risk_score: score,
          summary: "Elevated risk score (#{format('%.2f', score)}). #{reason_sentence}".strip,
          check_in: latest,
          detected_at: detected_at
        }
      end

      next_appt = patient.appointments.upcoming.first
      if score < 0.2 && next_appt && next_appt.starts_at.to_date <= Date.current + EARLY_SLOT_WINDOW_DAYS
        alerts << {
          kind: "stable_consider_cancelling",
          severity: "low",
          recommended_action: "cancel_appointment",
          risk_score: score,
          summary: "Stable recent check-in and an upcoming appointment within #{EARLY_SLOT_WINDOW_DAYS} days. Consider freeing the slot for a higher-need patient.",
          check_in: latest,
          detected_at: detected_at
        }
      end

      alerts
    end

    def self.consecutive_extreme_hyperglycemia?(check_ins)
      a, b = check_ins[0], check_ins[1]
      return false unless a && b
      return false unless a.glucose_mmol_l.present? && b.glucose_mmol_l.present?
      return false unless a.recorded_on && b.recorded_on

      consecutive_days = (a.recorded_on - b.recorded_on).to_i == 1
      return false unless consecutive_days

      a.glucose_mmol_l.to_f >= EXTREME_HYPER_THRESHOLD && b.glucose_mmol_l.to_f >= EXTREME_HYPER_THRESHOLD
    end
  end
end

