module SmartScheduling
  class RiskScorer
    def self.score(check_in)
      return 0.0 unless check_in

      score = 0.0

      glucose = check_in.glucose_mmol_l&.to_f
      if glucose
        score = [ score, 0.8 ].max if glucose >= 15
        score = [ score, 0.6 ].max if glucose >= 12 && glucose < 15
        score = [ score, 0.8 ].max if glucose <= 3.0
        score = [ score, 0.6 ].max if glucose > 3.0 && glucose <= 3.5
      end

      score = [ score, 0.5 ].max if check_in.symptom_dizziness? || check_in.symptom_blurred_vision?
      score = [ score, 0.4 ].max if check_in.symptom_foot_numbness?

      score = 1.0 if check_in.symptom_chest_pain? || check_in.symptom_shortness_of_breath?

      score
    end

    def self.reasons(check_in)
      return [] unless check_in

      reasons = []

      glucose = check_in.glucose_mmol_l&.to_f
      reasons << "high glucose (#{check_in.glucose_mmol_l} mmol/L)" if glucose && glucose >= 12
      reasons << "low glucose (#{check_in.glucose_mmol_l} mmol/L)" if glucose && glucose <= 3.5

      reasons << "foot numbness/tingling" if check_in.symptom_foot_numbness?
      reasons << "dizzy spells" if check_in.symptom_dizziness?
      reasons << "blurred vision" if check_in.symptom_blurred_vision?
      reasons << "chest pain" if check_in.symptom_chest_pain?
      reasons << "shortness of breath" if check_in.symptom_shortness_of_breath?

      reasons
    end

    def self.reason_sentence(check_in)
      items = reasons(check_in)
      return if items.empty?

      items.join(", ")
    end
  end
end

