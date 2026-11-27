class PatientPhone < ApplicationRecord
  belongs_to :patient

  validates :phone_number, presence: true
  validates :phone_number, uniqueness: { scope: :patient_id }
end
