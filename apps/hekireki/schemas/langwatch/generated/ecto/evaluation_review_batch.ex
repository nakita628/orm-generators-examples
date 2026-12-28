defmodule LangWatch.EvaluationReviewBatch do
  @moduledoc """
  One batch of an online evaluation's results that people reviewed, and what each of them said
  (ADR-283). It holds ids and the answers given, never trace text.
  """

  use Ecto.Schema

  @primary_key false

  @type t :: %__MODULE__{
          id: String.t(),
          project_id: String.t(),
          monitor_id: String.t(),
          evaluator_version: integer() | nil,
          items: map() | list() | String.t() | number() | boolean(),
          reviews: map() | list() | String.t() | number() | boolean(),
          created_by_id: String.t(),
          created_at: DateTime.t(),
          closed_at: DateTime.t() | nil,
          open_monitor_id: String.t() | nil
        }

  schema "EvaluationReviewBatch" do
    field(:id, :string, primary_key: true)
    field(:project_id, :string, source: :projectId)
    field(:monitor_id, :string, source: :monitorId)
    # The evaluator version every result in the batch was judged with; null when it has none
    field(:evaluator_version, :integer, source: :evaluatorVersion)
    # [{ evaluationId, traceId, passed, score, label }]
    field(:items, LangWatch.PrismaJson)
    # By evaluation id: { outcome, userId, annotationId, at }
    field(:reviews, LangWatch.PrismaJson, default: %{})
    field(:created_by_id, :string, source: :createdById)
    field(:created_at, LangWatch.PrismaDateTime, source: :createdAt)
    field(:closed_at, LangWatch.PrismaDateTime, source: :closedAt)
    # The monitor's id while the batch is open and null after, so only one is open at a time
    field(:open_monitor_id, :string, source: :openMonitorId)
  end
end