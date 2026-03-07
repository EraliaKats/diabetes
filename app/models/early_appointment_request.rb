class EarlyAppointmentRequest < ApplicationRecord
  belongs_to :user
  belongs_to :check_in, optional: true

  enum :status, { requested: "requested", offered: "offered", booked: "booked", dismissed: "dismissed" }, prefix: true

  validates :requested_at, presence: true
  validates :status, presence: true
  validates :window_days, presence: true, numericality: { only_integer: true, greater_than: 0, less_than: 365 }
  validates :requested_by_system, inclusion: { in: [ true, false ] }

  scope :open, -> { where(status: %w[requested offered]) }

  before_validation :default_requested_at, on: :create

  def target_by
    (requested_at || Time.current) + window_days.days
  end

  private

  def default_requested_at
    self.requested_at ||= Time.current
  end
end
