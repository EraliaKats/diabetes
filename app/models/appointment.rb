class Appointment < ApplicationRecord
  belongs_to :user

  enum :kind, { clinic: "clinic", phone: "phone", video: "video" }, prefix: true
  enum :status, { scheduled: "scheduled", cancelled: "cancelled", completed: "completed" }, prefix: true

  validates :starts_at, presence: true
  validates :kind, presence: true
  validates :status, presence: true

  scope :upcoming, -> { status_scheduled.where(starts_at: Time.current..).order(:starts_at) }

  def moved_earlier?
    return false if rescheduled_from_at.blank? || rescheduled_at.blank?

    starts_at < rescheduled_from_at
  end

  def moved_earlier_recently?(within: 14.days)
    moved_earlier? && rescheduled_at >= within.ago
  end
end
