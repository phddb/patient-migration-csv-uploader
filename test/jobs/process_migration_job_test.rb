require "test_helper"

class ProcessMigrationJobTest < ActiveJob::TestCase
  test "processes attached csv" do
    path = file_fixture("edge_cases.csv")
    result = MigrationResult.create!(csv_filename: "edge_cases.csv", status: "pending")
    result.csv_file.attach(io: File.open(path), filename: "edge_cases.csv", content_type: "text/csv")

    ProcessMigrationJob.perform_now(result.id)

    result.reload
    assert_equal "completed", result.status
    assert Patient.exists?(uid: "email-jane_doe_jane.doe@example.com")
  end
end
