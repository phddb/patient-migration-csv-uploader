require "test_helper"

class MigrationResultBroadcastTest < ActiveSupport::TestCase
  include Turbo::Broadcastable::TestHelper

  test "broadcast_progress! replaces the progress partial" do
    result = MigrationResult.create!(csv_filename: "demo.csv", status: "running")

    streams = capture_turbo_stream_broadcasts(result) do
      result.broadcast_progress!
    end

    assert_equal 1, streams.size
    assert_equal "replace", streams.first["action"]
    assert_equal ActionView::RecordIdentifier.dom_id(result, :progress), streams.first["target"]
  end

  test "process migration job broadcasts progress updates" do
    path = file_fixture("edge_cases.csv")
    result = MigrationResult.create!(csv_filename: "edge_cases.csv", status: "pending")
    result.csv_file.attach(io: File.open(path), filename: "edge_cases.csv", content_type: "text/csv")

    assert_turbo_stream_broadcasts result do
      ProcessMigrationJob.perform_now(result.id)
    end

    result.reload
    assert_equal "completed", result.status
  end
end
