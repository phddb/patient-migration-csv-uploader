class MigrationResultsController < ApplicationController
  def index
    @migration_results = MigrationResult.newest_first
  end

  def show
    @migration_result = MigrationResult.find(params[:id])
    @issues = @migration_result.migration_issues.order(:row_number, :severity)
  end

  def new
    @migration_result = MigrationResult.new
  end

  def create
    uploaded = params.dig(:migration_result, :csv_file)

    unless csv_upload?(uploaded)
      flash.now[:alert] = "Please upload a .csv file."
      @migration_result = MigrationResult.new
      render :new, status: :unprocessable_entity
      return
    end

    @migration_result = MigrationResult.new(
      csv_filename: uploaded.original_filename,
      status: "pending"
    )
    @migration_result.csv_file.attach(uploaded)

    if @migration_result.save
      ProcessMigrationJob.perform_later(@migration_result.id)
      redirect_to @migration_result, notice: "Migration queued."
    else
      flash.now[:alert] = @migration_result.errors.full_messages.to_sentence
      render :new, status: :unprocessable_entity
    end
  end

  private

  def csv_upload?(uploaded)
    return false if uploaded.blank?

    filename = uploaded.original_filename.to_s.downcase
    content_type = uploaded.content_type.to_s.downcase

    filename.end_with?(".csv") &&
      (content_type.blank? || content_type.in?(%w[text/csv application/csv text/plain application/vnd.ms-excel]))
  end
end
