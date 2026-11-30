require "test_helper"

class MigrationResultsControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  test "queues migration for csv upload and shows result" do
    assert_enqueued_with(job: ProcessMigrationJob) do
      post migration_results_path, params: {
        migration_result: {
          csv_file: fixture_file_upload("edge_cases.csv", "text/csv")
        }
      }
    end

    result = MigrationResult.order(:id).last
    assert_redirected_to migration_result_path(result)
    assert_equal "edge_cases.csv", result.csv_filename
    assert result.csv_file.attached?

    perform_enqueued_jobs
    result.reload

    assert_equal "completed", result.status
    get migration_result_path(result)
    assert_response :success
    assert_match(/Status:.*completed/m, response.body)
    assert_select "turbo-cable-stream-source"
  end

  test "rejects upload without csv extension" do
    file = Tempfile.new([ "patients", ".txt" ])
    file.write("a,b\n1,2\n")
    file.rewind

    upload = Rack::Test::UploadedFile.new(file.path, "text/plain")

    assert_no_enqueued_jobs only: ProcessMigrationJob do
      post migration_results_path, params: { migration_result: { csv_file: upload } }
    end

    assert_response :unprocessable_entity
  ensure
    file.close!
  end
end
