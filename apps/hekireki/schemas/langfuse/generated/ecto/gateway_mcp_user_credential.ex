defmodule Langfuse.GatewayMcpUserCredential do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Langfuse.PrismaDateTime, autogenerate: {Langfuse.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          encrypted_credential: String.t(),
          display_secret_key: String.t() | nil,
          expires_at: DateTime.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          organization: Langfuse.Organization.t() | nil,
          server: Langfuse.GatewayMcpServer.t() | nil,
          user: Langfuse.User.t() | nil
        }

  schema "gateway_mcp_user_credentials" do
    field(:id, :string, primary_key: true)
    field(:encrypted_credential, :string)
    field(:display_secret_key, :string)
    field(:expires_at, Langfuse.PrismaDateTime)
    belongs_to(:organization, Langfuse.Organization, foreign_key: :organization_id, type: :string)
    belongs_to(:server, Langfuse.GatewayMcpServer, foreign_key: :server_id, type: :string)
    belongs_to(:user, Langfuse.User, foreign_key: :user_id, type: :string)
    timestamps(inserted_at_source: :created_at)
  end
end