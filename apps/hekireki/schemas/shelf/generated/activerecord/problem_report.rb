class ProblemReport < ApplicationRecord
  self.table_name = "ProblemReport"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { Cuid.generate }
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :content, presence: true
  validates :noteId, uniqueness: true

  belongs_to :asset, foreign_key: "assetId", inverse_of: :problem_reports
  belongs_to :organization, foreign_key: "organizationId", inverse_of: :problem_reports
  belongs_to :reporter, class_name: "User", foreign_key: "reporterId", optional: true, inverse_of: :problem_reports
  belongs_to :resolved_by, class_name: "User", foreign_key: "resolvedById", optional: true,
                           inverse_of: :resolved_problem_reports
  belongs_to :note, foreign_key: "noteId", inverse_of: :problem_report
end
