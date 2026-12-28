# One batch of an online evaluation's results that people reviewed, and what each of them said
# (ADR-283). It holds ids and the answers given, never trace text.
#
# evaluatorVersion:: The evaluator version every result in the batch was judged with; null when it has none
# items:: [{ evaluationId, traceId, passed, score, label }]
# reviews:: By evaluation id: { outcome, userId, annotationId, at }
# openMonitorId:: The monitor's id while the batch is open and null after, so only one is open at a time
class EvaluationReviewBatch < ApplicationRecord
  self.table_name = "EvaluationReviewBatch"

  attribute :reviews, default: -> { JSON.parse("{}") }
  alias_attribute :created_at, :createdAt

  validates :projectId, presence: true
  validates :monitorId, presence: true
  validates :items, exclusion: { in: [ nil ] }
  validates :createdById, presence: true
  validates :openMonitorId, uniqueness: { allow_nil: true }
end
