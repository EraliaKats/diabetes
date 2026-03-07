class TriageAlert < ApplicationRecord
  belongs_to :user
  belongs_to :check_in, optional: true

  enum :severity, { critical: "critical", high: "high", medium: "medium", low: "low" }, prefix: true
  enum :status, { open: "open", resolved: "resolved", dismissed: "dismissed" }, prefix: true

  validates :kind, presence: true
  validates :severity, presence: true
  validates :status, presence: true
  validates :recommended_action, presence: true
  validates :summary, presence: true
  validates :detected_at, presence: true

  validates :risk_score,
            numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 },
            allow_nil: true

  scope :open_first, lambda {
    order(
      Arel.sql(
        "CASE severity " \
        "WHEN 'critical' THEN 0 " \
        "WHEN 'high' THEN 1 " \
        "WHEN 'medium' THEN 2 " \
        "WHEN 'low' THEN 3 " \
        "ELSE 9 END"
      ),
      detected_at: :desc
    )
  }

  scope :open_only, -> { status_open }
end
