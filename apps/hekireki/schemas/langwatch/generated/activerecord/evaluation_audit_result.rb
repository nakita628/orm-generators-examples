# One result of an online evaluation judged again by a stronger model (ADR-283). It is never a row
# of evaluation_runs, so nothing a customer reads as a result changes. Erased with its trace.
#
# evaluationId:: The stored result that was judged again
# day:: The UTC day it was judged again, YYYY-MM-DD
# agreement:: agrees | differs | not_compared
class EvaluationAuditResult < ApplicationRecord
  self.table_name = "EvaluationAuditResult"

  alias_attribute :created_at, :createdAt

  validates :projectId, presence: true, uniqueness: { scope: :evaluationId }
  validates :monitorId, presence: true
  validates :evaluationId, presence: true
  validates :traceId, presence: true
  validates :model, presence: true
  validates :day, presence: true
  validates :agreement, presence: true
end
