defmodule LangWatch.InsightRunInFlightProjection do
  @moduledoc """
  A daily insights schedule's last run that started, folded from its run events (modules/insight,
  ADR-004): in flight until it settles, then the last run: its start and how it ended.
  """

  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          id: String.t(),
          project_id: String.t(),
          run_id: String.t() | nil,
          conversation_id: String.t() | nil,
          started_at: float() | nil,
          last_settled_run_id: String.t() | nil,
          last_run_at: float() | nil,
          last_run_outcome: String.t() | nil,
          last_run_reason: String.t() | nil,
          last_run_filed: integer() | nil,
          last_run_renewed: integer() | nil,
          last_run_conversation_id: String.t() | nil,
          newest_run_id: String.t() | nil,
          newest_run_slot: float() | nil,
          newest_run_since: float() | nil,
          last_settled_run_slot: float() | nil,
          last_settled_run_since: float() | nil,
          last_settled_run_started_at: float() | nil,
          overtaken_run_id: String.t() | nil,
          overtaken_run_started_at: float() | nil,
          created_at: float(),
          updated_at: float(),
          occurred_at: float(),
          accepted_at: float(),
          last_event_id: String.t(),
          projection_version: String.t()
        }

  schema "InsightRunInFlightProjection" do
    # The schedule id, which is also its aggregate id.
    field(:id, :string, primary_key: true)
    field(:project_id, :string, source: :projectId)
    # The last run that started, its Langy conversation and when. NULL until one started.
    field(:run_id, :string, source: :runId)
    field(:conversation_id, :string, source: :conversationId)
    field(:started_at, :float, source: :startedAt)
    # The last run that settled, started or not, and how it ended. NULL until one did.
    field(:last_settled_run_id, :string, source: :lastSettledRunId)
    field(:last_run_at, :float, source: :lastRunAt)
    # filed | nothing | failed | skipped
    field(:last_run_outcome, :string, source: :lastRunOutcome)
    field(:last_run_reason, :string, source: :lastRunReason)
    field(:last_run_filed, :integer, source: :lastRunFiled)
    # How many insights the run found still true and renewed.
    field(:last_run_renewed, :integer, source: :lastRunRenewed)
    field(:last_run_conversation_id, :string, source: :lastRunConversationId)
    # The newest run the row took, started or settled: its id, its slot and when it started
    # (NULL on a run that did not carry it). An older run's event leaves the row. NULL until one.
    field(:newest_run_id, :string, source: :newestRunId)
    field(:newest_run_slot, :float, source: :newestRunSlot)
    field(:newest_run_since, :float, source: :newestRunSince)
    # The last settled run's slot and when it started (NULL on a run that did not carry it). An
    # outcome of a run older than it leaves the row. NULL until one settled.
    field(:last_settled_run_slot, :float, source: :lastSettledRunSlot)
    field(:last_settled_run_since, :float, source: :lastSettledRunSince)
    # When the last settled run's turn started. NULL on a run that never started.
    field(:last_settled_run_started_at, :float, source: :lastSettledRunStartedAt)
    # The run a newer run's start took the place of before it settled, and when its turn
    # started, so its own outcome still reads its start. NULL until a start took one's place.
    field(:overtaken_run_id, :string, source: :overtakenRunId)
    field(:overtaken_run_started_at, :float, source: :overtakenRunStartedAt)
    field(:created_at, :float, source: :createdAt)
    field(:updated_at, :float, source: :updatedAt)
    field(:occurred_at, :float, source: :occurredAt)
    field(:accepted_at, :float, source: :acceptedAt)
    field(:last_event_id, :string, source: :lastEventId)
    field(:projection_version, :string, source: :projectionVersion)
  end
end