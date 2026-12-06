# One suspension of one person (account-suspension module, ADR-209): what it changed, so a rerun
# finishes it and an unsuspend gives back exactly what it took. At most one open row per person
# (a partial unique index in the migration).
#
# status:: suspending, active, failed (out of sweep retries), lifting or lifted.
# actor:: Who ran it: { kind: "operator" | "agent", operatorUserId, requesterId?, requestId? }.
# failedSteps:: The steps the last run could not finish; empty once every step is done.
# retries:: Sweep reruns since the last operator run; at 5 the suspension is failed.
# lastRunAt:: When the last run ended, or a sweep claimed a rerun.
# counts:: What the runs changed, summed.
# needsHuman:: Organizations shared with another enabled member, left for a person.
# wasDeactivated:: Whether the account was already retired before the suspension, so a lift leaves it so.
# disabledOrganizationIds:: Memberships this suspension disabled, written before each change; a lift re-enables these.
# stoppedProjectIds:: Projects whose workflow runners this suspension stopped.
# liftAttemptId:: The lift attempt that may finish the row; a newer attempt overtakes it (ADR-209).
class AccountSuspension < ApplicationRecord
  self.table_name = "AccountSuspension"

  attribute :failedSteps, default: -> { [] }
  attribute :retries, default: 0
  attribute :needsHuman, default: -> { JSON.parse("[]") }
  attribute :wasDeactivated, default: false
  attribute :disabledOrganizationIds, default: -> { [] }
  attribute :stoppedProjectIds, default: -> { [] }
  alias_attribute :updated_at, :updatedAt

  validates :userId, presence: true
  validates :status, presence: true
  validates :reason, presence: true
  validates :actor, exclusion: { in: [ nil ] }
  validates :counts, exclusion: { in: [ nil ] }
end
