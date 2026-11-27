require "test_helper"
require "csv"

class PatientUidBuilderTest < ActiveSupport::TestCase
  test "prefers hin and normalized hip" do
    result = PatientUidBuilder.build(row(
      "health identifier" => "13",
      "health identifier province" => "Alberta",
      "first name" => "Ada",
      "last name" => "Lovelace",
      "email" => "ada@example.com"
    ))

    assert result.ok?
    assert_equal "hin-13_AB", result.uid
  end

  test "falls back to email when hin unknown" do
    result = PatientUidBuilder.build(row(
      "health identifier" => "unknown",
      "health identifier province" => "Alberta",
      "first name" => "John",
      "last name" => "Doe",
      "email" => "John.Doe@Example.com"
    ))

    assert_equal "email-john_doe_john.doe@example.com", result.uid
  end

  test "falls back to phone when email invalid" do
    result = PatientUidBuilder.build(row(
      "health identifier" => "unknown",
      "health identifier province" => "Alberta",
      "first name" => "John",
      "last name" => "Doe",
      "email" => "john.doe@example.com;",
      "phone" => "403-555-4568"
    ))

    assert_equal "phone-john_doe_+14035554568", result.uid
  end

  test "does not fall back to dob when phone missing" do
    result = PatientUidBuilder.build(row(
      "health identifier" => "unknown",
      "health identifier province" => "Alberta",
      "first name" => "John",
      "last name" => "Doe",
      "date of birth" => "1980-05-12"
    ))

    assert_not result.ok?
    assert_match(/No valid/, result.rejection_reason)
  end

  test "rejects when no identity path works" do
    result = PatientUidBuilder.build(row(
      "health identifier" => "unknown",
      "health identifier province" => "Narnia",
      "first name" => "John",
      "last name" => "Doe",
      "email" => "nope;",
      "phone" => "not-a-phone",
      "date of birth" => "1980-28-01"
    ))

    assert_not result.ok?
    assert_match(/No valid/, result.rejection_reason)
  end

  private

  def row(attrs)
    CSV::Row.new(attrs.keys, attrs.values)
  end
end
