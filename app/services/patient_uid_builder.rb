class PatientUidBuilder
  Result = Struct.new(:uid, :rejection_reason, keyword_init: true) do
    def ok?
      uid.present?
    end
  end

  def self.build(row)
    new(row).build
  end

  def initialize(row)
    @row = row
  end

  def build
    first = FieldNormalizer.name(@row["first name"])
    last = FieldNormalizer.name(@row["last name"])

    hin = FieldNormalizer.hin(@row["health identifier"])
    hip = FieldNormalizer.hip(@row["health identifier province"])
    return Result.new(uid: "hin-#{hin}_#{hip}") if hin.present? && hip.present?

    email = FieldNormalizer.email(@row["email"])
    return Result.new(uid: "email-#{first}_#{last}_#{email}") if email.present? && first.present? && last.present?

    phone = FieldNormalizer.normalized_phone(@row["phone"])
    return Result.new(uid: "phone-#{first}_#{last}_#{phone}") if phone.present? && first.present? && last.present?

    dob = FieldNormalizer.date_of_birth(@row["date of birth"])
    return Result.new(uid: "dob-#{first}_#{last}_#{dob.iso8601}") if dob.present? && first.present? && last.present?

    Result.new(rejection_reason: "No valid HIN/HIP, email, phone, or date of birth to build a UID")
  end
end
