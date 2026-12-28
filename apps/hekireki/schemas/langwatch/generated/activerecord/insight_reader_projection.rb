# One reader's own state on one insight (seen, done, kept, postponed, acted), folded from the
# same stream: a personal insight's owner, or each member reading a team insight.
#
# postponedUntil:: Out of the reader's Inbox until then; NULL when not postponed.
# postponedAt:: When they postponed it; NULL when not postponed.
# actedAt:: Their last press or comment on the card: when, action | comment, and the action a
#   press named (NULL for a comment). NULL until they made one.
class InsightReaderProjection < ApplicationRecord
  self.table_name = "InsightReaderProjection"

  validates :projectId, presence: true, uniqueness: { scope: [ :insightId, :userId ] }
  validates :insightId, presence: true
  validates :userId, presence: true
  validates :createdAt, presence: true
  validates :updatedAt, presence: true
  validates :occurredAt, presence: true
  validates :acceptedAt, presence: true
  validates :lastEventId, presence: true
  validates :projectionVersion, presence: true
end
