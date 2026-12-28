# The online evaluation a project's topics are read from (at most one per project), and the move
# from the daily topic clustering that created it: where its backfill got to and when it finished.
#
# monitorId:: The move's derived online evaluation id, written with the row; null once the move finished without one.
# monitorCreated:: Whether the move created its online evaluation; it creates it only while this is false.
# backfillAfter:: The backfill's window and last sent trace, `<since>..<before>|<ts>:<traceId>`; saved as
#   `<since>..<before>|` when the evaluation is marked created, before the first page.
# version:: Bumped by every write; a write lands only on the version its pass last read (ADR-266).
class TopicDefaultEvaluation < ApplicationRecord
  self.table_name = "TopicDefaultEvaluation"
  self.primary_key = "projectId"

  attribute :monitorCreated, default: false
  attribute :version, default: 0
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :evaluatorId, presence: true
end
