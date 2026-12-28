defmodule Langfuse.GatewayPolicy do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Langfuse.PrismaDateTime, autogenerate: {Langfuse.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          type: atom(),
          name: String.t(),
          config: map() | list() | String.t() | number() | boolean(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          organization: Langfuse.Organization.t() | nil,
          created_by_user: Langfuse.User.t() | nil
        }

  schema "gateway_policies" do
    field(:id, :string, primary_key: true)
    field(:type, Ecto.Enum, values: [:MODEL_ACCESS, :MODEL_RATE_LIMIT, :MCP_ACCESS])
    field(:name, :string)
    field(:config, Langfuse.PrismaJson, default: %{})
    belongs_to(:organization, Langfuse.Organization, foreign_key: :organization_id, type: :string)
    belongs_to(:created_by_user, Langfuse.User, foreign_key: :created_by, type: :string)
    timestamps(inserted_at_source: :created_at)
  end
end