class MigrationIssue < ApplicationRecord
  SEVERITIES = %w[rejection warning].freeze

  belongs_to :migration_result

  validates :row_number, presence: true
  validates :severity, inclusion: { in: SEVERITIES }
  validates :message, presence: true

  scope :rejections, -> { where(severity: "rejection") }
  scope :warnings, -> { where(severity: "warning") }
end
