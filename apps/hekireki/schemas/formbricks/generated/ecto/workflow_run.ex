defmodule Formbricks.WorkflowRun do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          workflow_id: String.t(),
          status: atom(),
          trigger_type: String.t(),
          survey_id: String.t() | nil,
          is_dry_run: boolean(),
          idempotency_key: String.t() | nil,
          attempt: integer(),
          next_attempt_at: DateTime.t() | nil,
          last_error_at: DateTime.t() | nil,
          trigger_payload: map() | list() | String.t() | number() | boolean(),
          data: map() | list() | String.t() | number() | boolean(),
          error: String.t() | nil,
          dispatched_at: DateTime.t() | nil,
          started_at: DateTime.t() | nil,
          finished_at: DateTime.t() | nil,
          caller_ip: String.t() | nil,
          content_deleted_at: DateTime.t() | nil,
          content_retention_days: integer() | nil,
          test_run_definition: map() | list() | String.t() | number() | boolean() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          workspace: Formbricks.Workspace.t() | nil,
          workflow_version: Formbricks.WorkflowVersion.t() | nil,
          response: Formbricks.Response.t() | nil,
          logs: [Formbricks.WorkflowRunLog.t()],
          last_run_of_schedules: [Formbricks.WorkflowSchedule.t()]
        }

  schema "WorkflowRun" do
    field(:id, :string, primary_key: true)
    field(:workflow_id, :string, source: :workflowId)
    field(:status, Ecto.Enum, values: [:queued, :running, :completed, :failed, :canceled, :skipped], default: :queued)
    field(:trigger_type, :string, source: :triggerType)
    field(:survey_id, :string, source: :surveyId)
    field(:is_dry_run, :boolean, default: false, source: :isDryRun)
    field(:idempotency_key, :string, source: :idempotencyKey)
    field(:attempt, :integer, default: 0)
    field(:next_attempt_at, Formbricks.PrismaDateTime, source: :nextAttemptAt)
    field(:last_error_at, Formbricks.PrismaDateTime, source: :lastErrorAt)
    # [WorkflowTriggerRunPayload]
    field(:trigger_payload, Formbricks.PrismaJson, source: :triggerPayload)
    # [WorkflowRunData]
    field(:data, Formbricks.PrismaJson, default: %{})
    field(:error, :string)
    field(:dispatched_at, Formbricks.PrismaDateTime, source: :dispatchedAt)
    field(:started_at, Formbricks.PrismaDateTime, source: :startedAt)
    field(:finished_at, Formbricks.PrismaDateTime, source: :finishedAt)
    # The caller's IP for a run started by a Webhook Secret URL call; shown in run detail.
    field(:caller_ip, :string, source: :callerIp)
    # When the run retention job cleared the run's content (ADR 0044): payload contents, run data, step
    # input, output and errors, the run error and the caller IP. Null while the content is kept.
    field(:content_deleted_at, Formbricks.PrismaDateTime, source: :contentDeletedAt)
    # The retention period in days that applied when the content was cleared ("Details deleted after N days").
    field(:content_retention_days, :integer, source: :contentRetentionDays)
    # The draft definition a Test run executed (ADR 0049), so its graph can be drawn after the draft
    # changes. Null for live runs (they point at `workflowVersionId`) and for Test runs saved before it
    # existed. Configuration like a version's definition, not run content: retention leaves it alone.
    # [WorkflowExecutableDefinition]
    field(:test_run_definition, Formbricks.PrismaJson, source: :testRunDefinition)
    field(:workspace_id, :string, source: :workspaceId)
    field(:workflow_version_id, :string, source: :workflowVersionId)
    field(:response_id, :string, source: :responseId)
    belongs_to(:workspace, Formbricks.Workspace, foreign_key: :workspace_id, define_field: false, type: :string)
    belongs_to(:workflow_version, Formbricks.WorkflowVersion, foreign_key: :workflow_version_id, define_field: false, type: :string)
    belongs_to(:response, Formbricks.Response, foreign_key: :response_id, define_field: false, type: :string)
    has_many(:logs, Formbricks.WorkflowRunLog, foreign_key: :run_id, references: :id)
    # The schedule whose last run this is, read to skip a firing while it is unfinished (ADR 0084).
    has_many(:last_run_of_schedules, Formbricks.WorkflowSchedule, foreign_key: :last_run_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end