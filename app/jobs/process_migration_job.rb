class ProcessMigrationJob < ApplicationJob
  queue_as :default

  def perform(migration_result_id)
    migration_result = MigrationResult.find(migration_result_id)
    PatientCsvImporter.new(migration_result).call
  end
end
