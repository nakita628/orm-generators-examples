# The `trace_erasure` aggregate's Postgres projection (ADR-217): one GDPR erasure request, who
# asked, for whom, which projects and how far each owner got, folded from the request's events.
# It holds no trace content.
class TraceErasureRequest < ApplicationRecord
  self.table_name = "TraceErasureRequest"

  attribute :projectIds, default: -> { [] }
  attribute :erasedTraceCount, default: 0
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :organizationId, presence: true
  validates :requestedByUserId, presence: true
  validates :subjectKind, presence: true
  validates :source, presence: true
  validates :traceCount, presence: true
  validates :status, presence: true
  validates :progress, exclusion: { in: [ nil ] }
  validates :timeline, exclusion: { in: [ nil ] }
  validates :requestedAt, presence: true
  validates :lastAppliedEventId, presence: true
  validates :lastAcceptedAt, presence: true
  validates :lastOccurredAt, presence: true
  validates :projectionVersion, presence: true
end
