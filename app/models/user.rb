class User < ApplicationRecord
  enum :role, { patient: "patient", clinician: "clinician" }, prefix: true

  has_many :check_ins, dependent: :destroy

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
  validates :role, presence: true

  before_validation :normalize_email

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end
