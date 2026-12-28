defmodule Langfuse.GatewayMcpServer do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Langfuse.PrismaDateTime, autogenerate: {Langfuse.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          type: atom(),
          name: String.t(),
          url: String.t() | nil,
          auth_type: atom(),
          auth_header_name: String.t() | nil,
          auth_header_prefix: String.t() | nil,
          oauth_config: map() | list() | String.t() | number() | boolean() | nil,
          encrypted_credential: String.t() | nil,
          disabled_capabilities: atom(),
          instructions: String.t() | nil,
          virtual_sources: map() | list() | String.t() | number() | boolean() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          organization: Langfuse.Organization.t() | nil,
          created_by_user: Langfuse.User.t() | nil,
          user_credentials: [Langfuse.GatewayMcpUserCredential.t()]
        }

  schema "gateway_mcp_servers" do
    field(:id, :string, primary_key: true)
    field(:type, Ecto.Enum, values: [:REMOTE, :VIRTUAL], default: :REMOTE)
    field(:name, :string)
    field(:url, :string)
    field(:auth_type, Ecto.Enum, values: [:NONE, :API_KEY_SHARED, :API_KEY_USER, :OAUTH_USER, :OAUTH_CLIENT_CREDENTIALS], default: :NONE)
    field(:auth_header_name, :string)
    field(:auth_header_prefix, :string)
    field(:oauth_config, Langfuse.PrismaJson)
    field(:encrypted_credential, :string)
    field(:disabled_capabilities, {:array, Ecto.Enum}, values: [:TOOLS, :PROMPTS, :RESOURCES])
    field(:instructions, :string)
    field(:virtual_sources, Langfuse.PrismaJson)
    belongs_to(:organization, Langfuse.Organization, foreign_key: :organization_id, type: :string)
    belongs_to(:created_by_user, Langfuse.User, foreign_key: :created_by, type: :string)
    has_many(:user_credentials, Langfuse.GatewayMcpUserCredential, foreign_key: :server_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end