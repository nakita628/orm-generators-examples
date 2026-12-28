# One backfill of an online evaluation over the traces a project already stores: where it stands,
# what it counted and spent, and how it ended (ADR-277).
#
# runningMonitorId:: The evaluation while the backfill runs, null once it ended: one runs per evaluation at a time
# evaluatorVersion:: The evaluator version that judges, null for an evaluation with no saved evaluator
# monitorRevision:: The evaluation's updatedAt when the backfill started; an edit since stops it
# status:: running, done or stopped
# stopReason:: user, amount, budget, changed, errors, limit, not_enabled, off, removed or stalled
# stopDetail:: The budget that stopped it by name, or the last error after 50 in a row
# cursorAt:: The last trace read, newest first; null before the first page
# readAll:: Every page was read; it ends once the sent traces settled
# expected:: How many traces the preview said it would judge
# limitUsd:: The most it spends; null only for an evaluation that pays no judge
# progressedAt:: When a page was read or a trace settled last
class OnlineEvaluationBackfill < ApplicationRecord
  self.table_name = "OnlineEvaluationBackfill"

  attribute :readAll, default: false
  attribute :expected, default: 0
  attribute :checked, default: 0
  attribute :matched, default: 0
  attribute :alreadyJudged, default: 0
  attribute :sent, default: 0
  attribute :judged, default: 0
  attribute :skipped, default: 0
  attribute :failed, default: 0
  attribute :errorStreak, default: 0
  attribute :spentUsd, default: 0
  alias_attribute :created_at, :createdAt

  validates :projectId, presence: true
  validates :monitorId, presence: true
  validates :runningMonitorId, uniqueness: { allow_nil: true }
  validates :monitorRevision, presence: true
  validates :fromAt, presence: true
  validates :toAt, presence: true
  validates :status, presence: true
  validates :progressedAt, presence: true
end
