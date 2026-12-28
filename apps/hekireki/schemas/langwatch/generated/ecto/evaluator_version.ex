defmodule LangWatch.EvaluatorVersion do
  @moduledoc """
  One immutable snapshot of an evaluator; the Evaluator row is always the latest.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          project_id: String.t(),
          evaluator_id: String.t(),
          version: integer(),
          name: String.t(),
          type: String.t(),
          config: map() | list() | String.t() | number() | boolean(),
          engine: map() | list() | String.t() | number() | boolean() | nil,
          workflow_id: String.t() | nil,
          workflow_version_id: String.t() | nil,
          commit_message: String.t() | nil,
          author_id: String.t() | nil,
          author_kind: String.t() | nil,
          inserted_at: DateTime.t()
        }

  schema "EvaluatorVersion" do
    field(:id, :string, primary_key: true)
    field(:project_id, :string, source: :projectId)
    field(:evaluator_id, :string, source: :evaluatorId)
    field(:version, :integer)
    field(:name, :string)
    field(:type, :string)
    field(:config, LangWatch.PrismaJson)
    # The engine this version snapshots (ADR-234); null for versions written before it.
    field(:engine, LangWatch.PrismaJson)
    field(:workflow_id, :string, source: :workflowId)
    # The workflow version this version runs; null runs the published one.
    field(:workflow_version_id, :string, source: :workflowVersionId)
    field(:commit_message, :string, source: :commitMessage)
    field(:author_id, :string, source: :authorId)
    # "user", "api_key" or "system": who wrote the version when authorId is null.
    field(:author_kind, :string, source: :authorKind)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end