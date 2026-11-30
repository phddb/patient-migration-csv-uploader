class MigrationResult < ApplicationRecord
  STATUSES = %w[pending running completed failed].freeze

  has_many :migration_issues, dependent: :destroy
  has_one_attached :csv_file

  validates :csv_filename, presence: true
  validates :status, inclusion: { in: STATUSES }

  scope :newest_first, -> { order(created_at: :desc) }

  def pending? = status == "pending"
  def running? = status == "running"
  def in_progress? = pending? || running?

  def broadcast_progress!
    broadcast_replace_to(
      self,
      target: ActionView::RecordIdentifier.dom_id(self, :progress),
      partial: "migration_results/progress",
      locals: { migration_result: self }
    )
  end
end
