defmodule LangWatch.TraceErasureRequest do
  @moduledoc """
  The `trace_erasure` aggregate's Postgres projection (ADR-217): one GDPR erasure request, who
  asked, for whom, which projects and how far each owner got, folded from the request's events.
  It holds no trace content.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          organization_id: String.t(),
          requested_by_user_id: String.t(),
          reference: String.t() | nil,
          subject_kind: String.t(),
          subject_user_id: String.t() | nil,
          source: String.t(),
          project_ids: [String.t()],
          trace_count: integer(),
          erased_trace_count: integer(),
          status: String.t(),
          progress: map() | list() | String.t() | number() | boolean(),
          timeline: map() | list() | String.t() | number() | boolean(),
          requested_at: DateTime.t(),
          erasing_started_at: DateTime.t() | nil,
          finished_at: DateTime.t() | nil,
          last_applied_event_id: String.t(),
          last_accepted_at: integer(),
          last_occurred_at: integer(),
          projection_version: String.t(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  schema "TraceErasureRequest" do
    field(:id, :string, primary_key: true)
    field(:organization_id, :string, source: :organizationId)
    field(:requested_by_user_id, :string, source: :requestedByUserId)
    field(:reference, :string)
    field(:subject_kind, :string, source: :subjectKind)
    field(:subject_user_id, :string, source: :subjectUserId)
    field(:source, :string)
    field(:project_ids, {:array, :string}, source: :projectIds)
    field(:trace_count, :integer, source: :traceCount)
    field(:erased_trace_count, :integer, default: 0, source: :erasedTraceCount)
    field(:status, :string)
    field(:progress, LangWatch.PrismaJson)
    field(:timeline, LangWatch.PrismaJson)
    field(:requested_at, LangWatch.PrismaDateTime, source: :requestedAt)
    field(:erasing_started_at, LangWatch.PrismaDateTime, source: :erasingStartedAt)
    field(:finished_at, LangWatch.PrismaDateTime, source: :finishedAt)
    field(:last_applied_event_id, :string, source: :lastAppliedEventId)
    field(:last_accepted_at, :integer, source: :lastAcceptedAt)
    field(:last_occurred_at, :integer, source: :lastOccurredAt)
    field(:projection_version, :string, source: :projectionVersion)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end