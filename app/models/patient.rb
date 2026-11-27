class Patient < ApplicationRecord
  SEX_VALUES = %w[M F NB U].freeze

  has_many :patient_emails, dependent: :destroy
  has_many :patient_phones, dependent: :destroy
  has_many :patient_addresses, dependent: :destroy

  validates :uid, presence: true, uniqueness: true
  validates :sex, inclusion: { in: SEX_VALUES }, allow_nil: true

  def preferred_email
    patient_emails.find_by(preferred: true) || patient_emails.first
  end

  def preferred_phone
    patient_phones.find_by(preferred: true) || patient_phones.first
  end

  def preferred_address
    patient_addresses.find_by(preferred: true) || patient_addresses.first
  end

  def full_name
    [ first_name, middle_name, last_name ].compact_blank.join(" ")
  end
end
