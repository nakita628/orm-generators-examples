defmodule Plunk.McpConnection do
  @moduledoc """
  An AI app a user signed in to Plunk from, and what they allowed it to do. Their own role in each
  project still applies on top, and is checked on every request.
  """

  use Ecto.Schema

  @primary_key {:id, :string, autogenerate: {Ecto.UUID, :generate, []}}
  @foreign_key_type :string
  @timestamps_opts [type: Plunk.PrismaDateTime, autogenerate: {Plunk.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          grant_id: String.t(),
          client_id: String.t(),
          client_name: String.t(),
          all_projects: boolean(),
          read_only: boolean(),
          can_create_projects: boolean(),
          last_used_at: DateTime.t() | nil,
          revoked_at: DateTime.t() | nil,
          inserted_at: DateTime.t(),
          user: Plunk.User.t() | nil,
          projects: [Plunk.McpConnectionProject.t()]
        }

  schema "mcp_connections" do
    field(:grant_id, :string, source: :grantId)
    field(:client_id, :string, source: :clientId)
    field(:client_name, :string, source: :clientName)
    # allProjects includes projects the user joins or creates later. Otherwise only `projects`.
    field(:all_projects, :boolean, default: false, source: :allProjects)
    field(:read_only, :boolean, default: false, source: :readOnly)
    field(:can_create_projects, :boolean, default: false, source: :canCreateProjects)
    field(:last_used_at, Plunk.PrismaDateTime, source: :lastUsedAt)
    field(:revoked_at, Plunk.PrismaDateTime, source: :revokedAt)
    field(:user_id, :string, source: :userId)
    belongs_to(:user, Plunk.User, foreign_key: :user_id, define_field: false)
    has_many(:projects, Plunk.McpConnectionProject, foreign_key: :connection_id)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end