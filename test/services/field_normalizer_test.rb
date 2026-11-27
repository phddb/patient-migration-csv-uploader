require "test_helper"

class FieldNormalizerTest < ActiveSupport::TestCase
  test "normalizes provinces" do
    assert_equal "AB", FieldNormalizer.hip("Alberta")
    assert_equal "BC", FieldNormalizer.hip("bc")
    assert_nil FieldNormalizer.hip("Narnia")
    assert_nil FieldNormalizer.hin("unknown")
    assert_nil FieldNormalizer.hin("")
  end

  test "validates email and dob" do
    assert_equal "a@b.com", FieldNormalizer.email("  A@B.com ")
    assert_nil FieldNormalizer.email("robert.williams@example.com;")
    assert_equal Date.new(1990, 1, 2), FieldNormalizer.date_of_birth("1990-01-02")
    assert_nil FieldNormalizer.date_of_birth("1989-28-04")
  end

  test "maps sex" do
    assert_equal "M", FieldNormalizer.sex("m")
    assert_equal "NB", FieldNormalizer.sex("NB")
    assert_equal "U", FieldNormalizer.sex("u")
    assert_equal :blank, FieldNormalizer.sex("")
    assert_equal :invalid, FieldNormalizer.sex("x")
  end

  test "validates canadian phones and keeps received form" do
    assert_equal "403-555-4568", FieldNormalizer.phone("403-555-4568")
    assert_equal "+14035554568", FieldNormalizer.normalized_phone("403-555-4568")
    assert_nil FieldNormalizer.phone("123")
    assert_nil FieldNormalizer.normalized_phone("123")
  end
end
