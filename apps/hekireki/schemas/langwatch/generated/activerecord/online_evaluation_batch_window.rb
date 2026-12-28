# One window of a batch-level online evaluation: what it matched and sent, and how it ended
# (ADR-261). The window's end identifies it; a row is claimed before the window runs.
#
# status:: running, judged, capped, limited, failed or crashed
# reportedAt:: When the batch clock recorded that the window's results settled (ADR-263)
# lateReadAt:: Its late traces are judged up to this time (ADR-261); null on an older release's window
# lateItems:: The late traces, or their conversations, that matched and sent already count (ADR-261)
# lateAfterTraceId:: The last trace a full read of its late traces reached, and when the read began (ADR-261)
# byConversation:: Whether its items are conversations; null on an older release's window: traces
class OnlineEvaluationBatchWindow < ApplicationRecord
  self.table_name = "OnlineEvaluationBatchWindow"

  attribute :matched, default: 0
  attribute :sent, default: 0
  attribute :lateItems, default: -> { [] }

  validates :projectId, presence: true, uniqueness: { scope: [ :monitorId, :periodEnd ] }
  validates :monitorId, presence: true
  validates :periodStart, presence: true
  validates :periodEnd, presence: true
  validates :status, presence: true
  validates :startedAt, presence: true
end
