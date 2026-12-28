# One person's verdict on one stored output of an experiment. Plain ids, no relations.
#
# resultKey:: "v1:" + sha256 of the output judged; see experiment-result-feedback-key.rules.ts
# runId:: The run it was last given in; information only, not part of the identity.
# rowIndex:: The run's row, not the board's.
# userId:: Null once the author is erased.
# verdict:: "up" or "down", checked by Zod at the boundary.
# category:: A short free-text label the author put on the output; checked for length by Zod.
class ExperimentResultFeedback < ApplicationRecord
  self.table_name = "ExperimentResultFeedback"

  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :projectId, presence: true,
                        uniqueness: { scope: [ :experimentId, :resultKey, :userId ], conditions: -> { where.not(userId: nil) } }
  validates :experimentId, presence: true
  validates :resultKey, presence: true
  validates :runId, presence: true
  validates :rowIndex, presence: true
  validates :targetId, presence: true
  validates :verdict, presence: true
end
