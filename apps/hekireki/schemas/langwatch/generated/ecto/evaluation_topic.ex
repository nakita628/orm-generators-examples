defmodule LangWatch.EvaluationTopic do
  @moduledoc """
  A topic an online evaluation's topic clustering found (ADR-262): its name, and the centroid and
  p95 distance later windows assign by. Kept apart from `Topic`, which the daily clustering owns.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          project_id: String.t(),
          monitor_id: String.t(),
          name: String.t(),
          centroid: map() | list() | String.t() | number() | boolean(),
          p95_distance: float(),
          embeddings_model: String.t(),
          inserted_at: DateTime.t()
        }

  schema "EvaluationTopic" do
    field(:id, :string, primary_key: true)
    field(:project_id, :string, source: :projectId)
    field(:monitor_id, :string, source: :monitorId)
    field(:name, :string)
    field(:centroid, LangWatch.PrismaJson)
    field(:p95_distance, :float, source: :p95Distance)
    field(:embeddings_model, :string, source: :embeddingsModel)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end