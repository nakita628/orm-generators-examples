defmodule LangWatch.TopicDefaultEvaluation do
  @moduledoc """
  The online evaluation a project's topics are read from (at most one per project), and the move
  from the daily topic clustering that created it: where its backfill got to and when it finished.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          project_id: String.t(),
          evaluator_id: String.t(),
          monitor_id: String.t() | nil,
          monitor_created: boolean(),
          backfill_after: String.t() | nil,
          moved_at: DateTime.t() | nil,
          version: integer(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  schema "TopicDefaultEvaluation" do
    field(:project_id, :string, primary_key: true, source: :projectId)
    field(:evaluator_id, :string, source: :evaluatorId)
    # The move's derived online evaluation id, written with the row; null once the move finished without one.
    field(:monitor_id, :string, source: :monitorId)
    # Whether the move created its online evaluation; it creates it only while this is false.
    field(:monitor_created, :boolean, default: false, source: :monitorCreated)
    # The backfill's window and last sent trace, `<since>..<before>|<ts>:<traceId>`; saved as
    # `<since>..<before>|` when the evaluation is marked created, before the first page.
    field(:backfill_after, :string, source: :backfillAfter)
    field(:moved_at, LangWatch.PrismaDateTime, source: :movedAt)
    # Bumped by every write; a write lands only on the version its pass last read (ADR-266).
    field(:version, :integer, default: 0)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end