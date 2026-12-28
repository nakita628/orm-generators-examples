defmodule LangWatch.OnlineEvaluationBackfill do
  @moduledoc """
  One backfill of an online evaluation over the traces a project already stores: where it stands,
  what it counted and spent, and how it ended (ADR-277).
  """

  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          id: String.t(),
          project_id: String.t(),
          monitor_id: String.t(),
          running_monitor_id: String.t() | nil,
          evaluator_version: integer() | nil,
          monitor_revision: DateTime.t(),
          from_at: DateTime.t(),
          to_at: DateTime.t(),
          status: String.t(),
          stop_reason: String.t() | nil,
          stop_detail: String.t() | nil,
          cursor_at: DateTime.t() | nil,
          cursor_trace_id: String.t() | nil,
          read_all: boolean(),
          expected: integer(),
          checked: integer(),
          matched: integer(),
          already_judged: integer(),
          sent: integer(),
          judged: integer(),
          skipped: integer(),
          failed: integer(),
          error_streak: integer(),
          spent_usd: float(),
          limit_usd: float() | nil,
          created_by_id: String.t() | nil,
          created_at: DateTime.t(),
          progressed_at: DateTime.t(),
          finished_at: DateTime.t() | nil
        }

  schema "OnlineEvaluationBackfill" do
    field(:id, :string, primary_key: true)
    field(:project_id, :string, source: :projectId)
    field(:monitor_id, :string, source: :monitorId)
    # The evaluation while the backfill runs, null once it ended: one runs per evaluation at a time
    field(:running_monitor_id, :string, source: :runningMonitorId)
    # The evaluator version that judges, null for an evaluation with no saved evaluator
    field(:evaluator_version, :integer, source: :evaluatorVersion)
    # The evaluation's updatedAt when the backfill started; an edit since stops it
    field(:monitor_revision, LangWatch.PrismaDateTime, source: :monitorRevision)
    field(:from_at, LangWatch.PrismaDateTime, source: :fromAt)
    field(:to_at, LangWatch.PrismaDateTime, source: :toAt)
    # running, done or stopped
    field(:status, :string)
    # user, amount, budget, changed, errors, limit, not_enabled, off, removed or stalled
    field(:stop_reason, :string, source: :stopReason)
    # The budget that stopped it by name, or the last error after 50 in a row
    field(:stop_detail, :string, source: :stopDetail)
    # The last trace read, newest first; null before the first page
    field(:cursor_at, LangWatch.PrismaDateTime, source: :cursorAt)
    field(:cursor_trace_id, :string, source: :cursorTraceId)
    # Every page was read; it ends once the sent traces settled
    field(:read_all, :boolean, default: false, source: :readAll)
    # How many traces the preview said it would judge
    field(:expected, :integer, default: 0)
    field(:checked, :integer, default: 0)
    field(:matched, :integer, default: 0)
    field(:already_judged, :integer, default: 0, source: :alreadyJudged)
    field(:sent, :integer, default: 0)
    field(:judged, :integer, default: 0)
    field(:skipped, :integer, default: 0)
    field(:failed, :integer, default: 0)
    field(:error_streak, :integer, default: 0, source: :errorStreak)
    field(:spent_usd, :float, default: 0.0, source: :spentUsd)
    # The most it spends; null only for an evaluation that pays no judge
    field(:limit_usd, :float, source: :limitUsd)
    field(:created_by_id, :string, source: :createdById)
    field(:created_at, LangWatch.PrismaDateTime, source: :createdAt)
    # When a page was read or a trace settled last
    field(:progressed_at, LangWatch.PrismaDateTime, source: :progressedAt)
    field(:finished_at, LangWatch.PrismaDateTime, source: :finishedAt)
  end
end