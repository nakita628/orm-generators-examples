defmodule Langfuse.FacetEvaluatorOutputConfig do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Langfuse.PrismaDateTime, autogenerate: {Langfuse.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          evaluator_id: String.t(),
          clustering: map() | list() | String.t() | number() | boolean(),
          display: map() | list() | String.t() | number() | boolean(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          evaluator: Langfuse.Evaluator.t() | nil,
          project: Langfuse.Project.t() | nil
        }

  schema "facet_evaluator_output_configs" do
    field(:clustering, Langfuse.PrismaJson, default: %{})
    field(:display, Langfuse.PrismaJson, default: %{})
    field(:evaluator_id, :string, primary_key: true)
    belongs_to(:evaluator, Langfuse.Evaluator, foreign_key: :evaluator_id, define_field: false, type: :string)
    belongs_to(:project, Langfuse.Project, foreign_key: :project_id, type: :string)
    timestamps(inserted_at_source: :created_at)
  end
end