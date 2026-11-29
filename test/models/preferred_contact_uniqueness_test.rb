require "test_helper"

class PreferredContactUniquenessTest < ActiveSupport::TestCase
  setup do
    @patient = Patient.create!(uid: "test-preferred-uniqueness")
  end

  test "patient can have only one preferred email" do
    @patient.patient_emails.create!(email: "a@example.com", preferred: true)

    assert_raises(ActiveRecord::RecordNotUnique) do
      @patient.patient_emails.create!(email: "b@example.com", preferred: true)
    end

    assert_difference -> { @patient.patient_emails.count }, 1 do
      @patient.patient_emails.create!(email: "c@example.com", preferred: false)
    end
  end

  test "patient can have only one preferred phone" do
    @patient.patient_phones.create!(phone_number: "403-555-1111", preferred: true)

    assert_raises(ActiveRecord::RecordNotUnique) do
      @patient.patient_phones.create!(phone_number: "403-555-2222", preferred: true)
    end

    assert_difference -> { @patient.patient_phones.count }, 1 do
      @patient.patient_phones.create!(phone_number: "403-555-3333", preferred: false)
    end
  end

  test "patient can have only one preferred address" do
    @patient.patient_addresses.create!(address_1: "1 Main St", city: "Calgary", preferred: true)

    assert_raises(ActiveRecord::RecordNotUnique) do
      @patient.patient_addresses.create!(address_1: "2 Main St", city: "Calgary", preferred: true)
    end

    assert_difference -> { @patient.patient_addresses.count }, 1 do
      @patient.patient_addresses.create!(address_1: "3 Main St", city: "Calgary", preferred: false)
    end
  end
end
