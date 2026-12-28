# One row per enabled workflow with a Schedule trigger (ADR 0083), written in the transaction that
# enables, disables or archives it. Kept off the `Workflow` row so a firing never moves its `updatedAt`,
# which the editor uses to detect conflicting edits. The tick reads the rows whose `nextRunAt` has passed.
#
# nextRunAt:: The next scheduled time; moved on by the tick, only from the value it read.
# last_run:: The last run this schedule started; a firing while it is queued or running is skipped.
class WorkflowSchedule < ApplicationRecord
  self.table_name = "WorkflowSchedule"
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid2.call }

  validates :workflowId, uniqueness: true
  validates :nextRunAt, presence: true

  belongs_to :workflow, foreign_key: "workflowId", inverse_of: :schedule
  belongs_to :workspace, foreign_key: "workspaceId", inverse_of: :workflow_schedules
  belongs_to :last_run, class_name: "WorkflowRun", foreign_key: "lastRunId", optional: true,
                        inverse_of: :last_run_of_schedules
end
