require "test_helper"

class PatientCsvImporterTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  test "imports sample clinic csv idempotently" do
    result = migrate_fixture("patient_demographics.csv")

    assert_equal "completed", result.status
    first_count = Patient.count
    assert first_count.positive?
    assert result.accepted_count.positive?

    second = migrate_fixture("patient_demographics.csv")
    assert_equal "completed", second.status
    assert_equal first_count, Patient.count
  end

  test "adds new contact details and records warnings without rejecting valid rows" do
    result = migrate_fixture("edge_cases.csv")

    assert_equal "completed", result.status

    jane = Patient.find_by!(uid: "email-jane_doe_jane.doe@example.com")
    assert_equal 1, jane.patient_emails.count
    assert_equal 2, jane.patient_phones.count
    assert jane.patient_phones.find_by!(phone_number: "403-555-1111").preferred?
    assert_not jane.patient_phones.find_by!(phone_number: "403-555-2222").preferred?
    assert_equal 2, jane.patient_addresses.count

    bad_email_patient = Patient.find_by!(uid: "hin-13_AB")
    assert_equal 0, bad_email_patient.patient_emails.count

    assert result.migration_issues.warnings.any? { |i| i.message.match?(/Invalid email/) }
    assert result.migration_issues.warnings.any? { |i| i.message.match?(/Invalid date of birth/) }
    assert result.migration_issues.rejections.any? { |i| i.message.match?(/No valid/) }
  end

  test "blank does not overwrite and valid overwrite warns" do
    first = migrate_csv(<<~CSV)
      health identifier,health identifier province,first name,last name,middle name,phone,email,address 1,address 2,address province,address city,address postal code,date of birth,sex
      99,Alberta,Ann,Smith,,403-555-9999,ann@example.com,1 A St,,Alberta,Edmonton,T5J2R0,1990-01-01,F
    CSV

    assert_equal "completed", first.status
    patient = Patient.find_by!(uid: "hin-99_AB")
    assert_equal "Ann", patient.first_name
    assert_equal "F", patient.sex

    second = migrate_csv(<<~CSV)
      health identifier,health identifier province,first name,last name,middle name,phone,email,address 1,address 2,address province,address city,address postal code,date of birth,sex
      99,Alberta,,Smith,,,,,, ,,,, ,
    CSV

    patient.reload
    assert_equal "Ann", patient.first_name
    assert_equal "F", patient.sex

    third = migrate_csv(<<~CSV)
      health identifier,health identifier province,first name,last name,middle name,phone,email,address 1,address 2,address province,address city,address postal code,date of birth,sex
      99,Alberta,Annie,Smith,,403-555-9999,ann@example.com,1 A St,,Alberta,Edmonton,T5J2R0,1990-01-01,M
    CSV

    patient.reload
    assert_equal "Annie", patient.first_name
    assert_equal "M", patient.sex
    assert third.migration_issues.warnings.any? { |i| i.message.match?(/Overwrote first_name/) }
    assert third.migration_issues.warnings.any? { |i| i.message.match?(/Overwrote sex/) }
  end

  private

  def migrate_fixture(name)
    migrate_file(file_fixture(name))
  end

  def migrate_csv(contents)
    path = Rails.root.join("tmp", "test-#{SecureRandom.hex}.csv")
    File.write(path, contents)
    migrate_file(path)
  ensure
    FileUtils.rm_f(path) if path
  end

  def migrate_file(path)
    result = MigrationResult.create!(csv_filename: File.basename(path.to_s), status: "pending")
    result.csv_file.attach(
      io: File.open(path),
      filename: File.basename(path.to_s),
      content_type: "text/csv"
    )
    PatientCsvImporter.new(result).call
    result.reload
  end
end
