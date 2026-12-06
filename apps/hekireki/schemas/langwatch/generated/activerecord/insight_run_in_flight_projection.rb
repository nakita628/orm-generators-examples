# A daily insights schedule's last run that started, folded from its run events (modules/insight,
# ADR-004): in flight until it settles, then the last run: its start and how it ended.
#
# id:: The schedule id, which is also its aggregate id.
# runId:: The last run that started, its Langy conversation and when. NULL until one started.
# lastSettledRunId:: The last run that settled, started or not, and how it ended. NULL until one did.
# lastRunOutcome:: filed | nothing | failed | skipped
# lastRunRenewed:: How many insights the run found still true and renewed.
# newestRunId:: The newest run the row took, started or settled: its id, its slot and when it started
#   (NULL on a run that did not carry it). An older run's event leaves the row. NULL until one.
# lastSettledRunSlot:: The last settled run's slot and when it started (NULL on a run that did not carry it). An
#   outcome of a run older than it leaves the row. NULL until one settled.
# lastSettledRunStartedAt:: When the last settled run's turn started. NULL on a run that never started.
# overtakenRunId:: The run a newer run's start took the place of before it settled, and when its turn
#   started, so its own outcome still reads its start. NULL until a start took one's place.
class InsightRunInFlightProjection < ApplicationRecord
  self.table_name = "InsightRunInFlightProjection"

  validates :projectId, presence: true
  validates :createdAt, presence: true
  validates :updatedAt, presence: true
  validates :occurredAt, presence: true
  validates :acceptedAt, presence: true
  validates :lastEventId, presence: true
  validates :projectionVersion, presence: true
end
