class CheckIn < ApplicationRecord
  belongs_to :user
  has_many :early_appointment_requests, dependent: :nullify
  has_many :triage_alerts, dependent: :nullify

  validates :recorded_on, presence: true, uniqueness: { scope: :user_id }

  validates :glucose_mmol_l,
            numericality: { greater_than: 0, less_than: 40 },
            allow_nil: true

  validates :systolic_bp,
            numericality: { only_integer: true, greater_than: 50, less_than: 260 },
            allow_nil: true

  validates :diastolic_bp,
            numericality: { only_integer: true, greater_than: 30, less_than: 160 },
            allow_nil: true

  validates :weight_kg,
            numericality: { greater_than: 0, less_than: 400 },
            allow_nil: true

  validate :blood_pressure_pair_is_complete

  private

  def blood_pressure_pair_is_complete
    return if systolic_bp.blank? && diastolic_bp.blank?
    return if systolic_bp.present? && diastolic_bp.present?

    errors.add(:base, "Please enter both systolic and diastolic blood pressure (e.g. 120/80).")
  end
end
