# deleted:: Tombstone: if this is the latest row at or before the requested revision,
#   omit the document rather than falling back to an older row.
class ReportVersionDocument < ApplicationRecord
  self.primary_key = %w[report_id report_version document_id]

  attribute :properties, default: -> { JSON.parse("{}") }
  attribute :deleted, default: false

  validates :title, presence: true
  validates :blocks, exclusion: { in: [ nil ] }

  belongs_to :report_version, foreign_key: %i[report_id report_version], inverse_of: :documents
end
