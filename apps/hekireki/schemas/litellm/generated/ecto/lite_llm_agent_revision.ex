defmodule LiteLLM.LiteLLMAgentRevision do
  use Ecto.Schema

  @primary_key {:id, :string, autogenerate: {Ecto.UUID, :generate, []}}
  @foreign_key_type :string
  @timestamps_opts [type: LiteLLM.PrismaDateTime, autogenerate: {LiteLLM.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          resource_type: String.t(),
          resource_id: String.t(),
          team_id: String.t() | nil,
          team_created_at: DateTime.t() | nil,
          kind: String.t(),
          made_from: integer() | nil,
          version: integer() | nil,
          restored_from: integer() | nil,
          status: String.t(),
          created_by: String.t(),
          decided_by: String.t() | nil,
          decided_at: DateTime.t() | nil,
          note: String.t() | nil,
          config: String.t() | nil,
          inserted_at: DateTime.t()
        }

  schema "LiteLLM_AgentRevision" do
    field(:resource_type, :string, default: "agent")
    field(:resource_id, :string)
    field(:team_id, :string)
    field(:team_created_at, LiteLLM.PrismaDateTime)
    field(:kind, :string)
    field(:made_from, :integer)
    field(:version, :integer)
    field(:restored_from, :integer)
    field(:status, :string)
    field(:created_by, :string)
    field(:decided_by, :string)
    field(:decided_at, LiteLLM.PrismaDateTime)
    field(:note, :string)
    field(:config, :string)
    timestamps(inserted_at_source: :created_at, updated_at: false)
  end
end