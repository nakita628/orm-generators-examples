defmodule LangWatch.OnlineEvaluationBatchWindow do
  @moduledoc """
  One window of a batch-level online evaluation: what it matched and sent, and how it ended
  (ADR-261). The window's end identifies it; a row is claimed before the window runs.
  """

  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          id: String.t(),
          project_id: String.t(),
          monitor_id: String.t(),
          period_start: DateTime.t(),
          period_end: DateTime.t(),
          status: String.t(),
          matched: integer(),
          sent: integer(),
          error: String.t() | nil,
          started_at: DateTime.t(),
          finished_at: DateTime.t() | nil,
          reported_at: DateTime.t() | nil,
          late_read_at: DateTime.t() | nil,
          late_items: [String.t()],
          late_after_trace_id: String.t() | nil,
          late_since_at: DateTime.t() | nil,
          by_conversation: boolean() | nil
        }

  schema "OnlineEvaluationBatchWindow" do
    field(:id, :string, primary_key: true)
    field(:project_id, :string, source: :projectId)
    field(:monitor_id, :string, source: :monitorId)
    field(:period_start, LangWatch.PrismaDateTime, source: :periodStart)
    field(:period_end, LangWatch.PrismaDateTime, source: :periodEnd)
    # running, judged, capped, limited, failed or crashed
    field(:status, :string)
    field(:matched, :integer, default: 0)
    field(:sent, :integer, default: 0)
    field(:error, :string)
    field(:started_at, LangWatch.PrismaDateTime, source: :startedAt)
    field(:finished_at, LangWatch.PrismaDateTime, source: :finishedAt)
    # When the batch clock recorded that the window's results settled (ADR-263)
    field(:reported_at, LangWatch.PrismaDateTime, source: :reportedAt)
    # Its late traces are judged up to this time (ADR-261); null on an older release's window
    field(:late_read_at, LangWatch.PrismaDateTime, source: :lateReadAt)
    # The late traces, or their conversations, that matched and sent already count (ADR-261)
    field(:late_items, {:array, :string}, source: :lateItems)
    # The last trace a full read of its late traces reached, and when the read began (ADR-261)
    field(:late_after_trace_id, :string, source: :lateAfterTraceId)
    field(:late_since_at, LangWatch.PrismaDateTime, source: :lateSinceAt)
    # Whether its items are conversations; null on an older release's window: traces
    field(:by_conversation, :boolean, source: :byConversation)
  end
end