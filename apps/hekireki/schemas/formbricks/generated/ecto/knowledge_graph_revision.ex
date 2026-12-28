defmodule Formbricks.KnowledgeGraphRevision do
  @moduledoc """
  Immutable context versions, including the initial empty graph. Written in the graph transaction.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          graph_id: String.t(),
          revision: integer(),
          document: map() | list() | String.t() | number() | boolean(),
          inserted_at: DateTime.t(),
          graph: Formbricks.KnowledgeGraph.t() | nil
        }

  schema "KnowledgeGraphRevision" do
    field(:revision, :integer, primary_key: true)
    field(:document, Formbricks.PrismaJson)
    field(:graph_id, :string, primary_key: true, source: :graphId)
    belongs_to(:graph, Formbricks.KnowledgeGraph, foreign_key: :graph_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :created_at, updated_at: false)
  end
end