class PatientRowImporter
  def initialize(migration_result:, row:, row_number:)
    @migration_result = migration_result
    @row = row
    @row_number = row_number
    @warnings = []
  end

  def call
    uid_result = PatientUidBuilder.build(@row)
    unless uid_result.ok?
      record_issue("rejection", uid_result.rejection_reason)
      @migration_result.increment!(:rejected_count)
      @migration_result.broadcast_progress!
      return
    end

    Patient.transaction do
      patient = Patient.find_or_initialize_by(uid: uid_result.uid)
      apply_scalars!(patient)
      patient.save!
      apply_email!(patient)
      apply_phone!(patient)
      apply_address!(patient)
    end

    @warnings.each { |message| record_issue("warning", message) }
    @migration_result.increment!(:warning_count, @warnings.size) if @warnings.any?
    @migration_result.increment!(:accepted_count)
    @migration_result.broadcast_progress!
  rescue StandardError => e
    record_issue("rejection", "Unexpected error: #{e.message}")
    @migration_result.increment!(:rejected_count)
    @migration_result.broadcast_progress!
  end

  private

  def apply_scalars!(patient)
    assign_scalar!(patient, :first_name, display_name(@row["first name"]))
    assign_scalar!(patient, :last_name, display_name(@row["last name"]))
    assign_scalar!(patient, :middle_name, display_name(@row["middle name"]))

    hin = FieldNormalizer.hin(@row["health identifier"])
    assign_scalar!(patient, :health_identifier_number, hin)

    hip = FieldNormalizer.hip(@row["health identifier province"])
    if @row["health identifier province"].present? && hip.blank?
      @warnings << "Invalid health identifier province #{@row['health identifier province'].inspect}; not stored"
    else
      assign_scalar!(patient, :health_identifier_province, hip)
    end

    raw_dob = @row["date of birth"]
    if raw_dob.present?
      dob = FieldNormalizer.date_of_birth(raw_dob)
      if dob.nil?
        @warnings << "Invalid date of birth #{raw_dob.inspect}; not stored"
      else
        assign_scalar!(patient, :date_of_birth, dob)
      end
    end

    sex_result = FieldNormalizer.sex(@row["sex"])
    case sex_result
    when :blank
      # blank does not overwrite
    when :invalid
      @warnings << "Unrecognized sex #{@row['sex'].inspect}; not stored"
    else
      assign_scalar!(patient, :sex, sex_result)
    end
  end

  def assign_scalar!(patient, attribute, new_value)
    return if new_value.blank?

    current = patient.public_send(attribute)
    if patient.persisted? && current.present? && current != new_value
      @warnings << "Overwrote #{attribute} from #{current.inspect} to #{new_value.inspect}"
    end
    patient[attribute] = new_value
  end

  def apply_email!(patient)
    raw = @row["email"]
    return if raw.blank?

    email = FieldNormalizer.email(raw)
    if email.nil?
      @warnings << "Invalid email #{raw.inspect}; not stored"
      return
    end

    existing = patient.patient_emails.find_by(email: email)
    return if existing

    patient.patient_emails.create!(
      email: email,
      preferred: patient.patient_emails.none?
    )
  end

  def apply_phone!(patient)
    raw = @row["phone"]
    return if raw.blank?

    phone = FieldNormalizer.phone(raw)
    if phone.nil?
      @warnings << "Invalid phone #{raw.inspect}; not stored"
      return
    end

    canonical = FieldNormalizer.normalized_phone(phone)
    existing = patient.patient_phones.detect { |p| FieldNormalizer.normalized_phone(p.phone_number) == canonical }
    return if existing

    patient.patient_phones.create!(
      phone_number: phone,
      preferred: patient.patient_phones.none?
    )
  end

  def apply_address!(patient)
    address_1 = FieldNormalizer.address_line(@row["address 1"])
    address_2 = FieldNormalizer.address_line(@row["address 2"])
    city = FieldNormalizer.city(@row["address city"])
    province = FieldNormalizer.hip(@row["address province"])
    postal_code = FieldNormalizer.postal_code(@row["address postal code"])

    if [ @row["address 1"], @row["address 2"], @row["address city"], @row["address province"], @row["address postal code"] ]
         .all?(&:blank?)
      return
    end

    if @row["address province"].present? && province.blank?
      @warnings << "Invalid address province #{@row['address province'].inspect}; stored as blank province"
    end

    attrs = {
      address_1: address_1,
      address_2: address_2,
      city: city,
      province: province,
      postal_code: postal_code
    }

    existing = patient.patient_addresses.find_by(attrs)
    return if existing

    patient.patient_addresses.create!(
      attrs.merge(preferred: patient.patient_addresses.none?)
    )
  end

  def display_name(value)
    return nil if value.blank?

    value.to_s.strip
  end

  def record_issue(severity, message)
    @migration_result.migration_issues.create!(
      row_number: @row_number,
      severity: severity,
      message: message,
      raw_payload: @row.to_h
    )
  end
end
