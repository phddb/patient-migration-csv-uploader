require "test_helper"

class PatientsControllerTest < ActionDispatch::IntegrationTest
  test "index and show" do
    patient = Patient.create!(
      uid: "hin-1_AB",
      first_name: "Test",
      last_name: "Patient",
      health_identifier_number: "1",
      health_identifier_province: "AB",
      sex: "F"
    )
    patient.patient_emails.create!(email: "test@example.com", preferred: true)

    get patients_path
    assert_response :success
    assert_match(/Test Patient/, response.body)
    assert_match(/test@example.com/, response.body)

    get patient_path(patient)
    assert_response :success
    assert_match(/hin-1_AB/, response.body)
    assert_match(/test@example.com/, response.body)
    assert_select "td", text: "1"
    assert_select "td", text: "AB"
  end
end
