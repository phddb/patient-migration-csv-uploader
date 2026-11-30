require "csv"

class PatientCsvImporter
  def initialize(migration_result)
    @migration_result = migration_result
  end

  def call
    @migration_result.update!(status: "running", error_message: nil)
    @migration_result.broadcast_progress!

    unless @migration_result.csv_file.attached?
      fail_migration!("CSV file is missing")
      return
    end

    @migration_result.csv_file.open do |file|
      CSV.foreach(file.path, headers: true).with_index(2) do |row, row_number|
        PatientRowImporter.new(
          migration_result: @migration_result,
          row: row,
          row_number: row_number
        ).call
      end
    end

    @migration_result.update!(status: "completed")
    @migration_result.broadcast_progress!
  rescue StandardError => e
    fail_migration!(e.message)
    raise
  end

  private

  def fail_migration!(message)
    @migration_result.update!(status: "failed", error_message: message)
    @migration_result.broadcast_progress!
  end
end
