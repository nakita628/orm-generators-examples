defmodule Formbricks.WorkflowSchedule do
  @moduledoc """
  One row per enabled workflow with a Schedule trigger (ADR 0083), written in the transaction that
  enables, disables or archives it. Kept off the `Workflow` row so a firing never moves its `updatedAt`,
  which the editor uses to detect conflicting edits. The tick reads the rows whose `nextRunAt` has passed.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          next_run_at: DateTime.t(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          workflow: Formbricks.Workflow.t() | nil,
          workspace: Formbricks.Workspace.t() | nil,
          last_run: Formbricks.WorkflowRun.t() | nil
        }

  schema "WorkflowSchedule" do
    field(:id, :string, primary_key: true)
    # The next scheduled time; moved on by the tick, only from the value it read.
    field(:next_run_at, Formbricks.PrismaDateTime, source: :nextRunAt)
    field(:workflow_id, :string, source: :workflowId)
    field(:workspace_id, :string, source: :workspaceId)
    field(:last_run_id, :string, source: :lastRunId)
    belongs_to(:workflow, Formbricks.Workflow, foreign_key: :workflow_id, define_field: false, type: :string)
    belongs_to(:workspace, Formbricks.Workspace, foreign_key: :workspace_id, define_field: false, type: :string)
    # The last run this schedule started; a firing while it is queued or running is skipped.
    belongs_to(:last_run, Formbricks.WorkflowRun, foreign_key: :last_run_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :created_at)
  end
end