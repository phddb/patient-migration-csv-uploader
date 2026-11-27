class PatientEmail < ApplicationRecord
  belongs_to :patient

  validates :email, presence: true
  validates :email, uniqueness: { scope: :patient_id }
end
