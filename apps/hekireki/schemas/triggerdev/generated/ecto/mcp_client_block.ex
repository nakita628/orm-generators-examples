defmodule Trigger.McpClientBlock do
  @moduledoc """
  An OAuth client blocked from an organization's MCP access, for one member or for everyone.
  scopeKey is the userId for CONNECTION and "*" for ORGANIZATION_CLIENT (a CHECK enforces it).
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Trigger.PrismaDateTime, autogenerate: {Trigger.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          scope: atom(),
          scope_key: String.t(),
          inserted_at: DateTime.t(),
          organization: Trigger.Organization.t() | nil,
          user: Trigger.User.t() | nil,
          oauth_client: Trigger.OAuthClient.t() | nil,
          blocked_by: Trigger.User.t() | nil
        }

  schema "McpClientBlock" do
    field(:id, :string, primary_key: true)
    field(:scope, Ecto.Enum, values: [:CONNECTION, :ORGANIZATION_CLIENT])
    field(:scope_key, :string, source: :scopeKey)
    field(:organization_id, :string, source: :organizationId)
    field(:user_id, :string, source: :userId)
    field(:oauth_client_id, :string, source: :oauthClientId)
    field(:blocked_by_id, :string, source: :blockedById)
    belongs_to(:organization, Trigger.Organization, foreign_key: :organization_id, define_field: false, type: :string)
    belongs_to(:user, Trigger.User, foreign_key: :user_id, define_field: false, type: :string)
    belongs_to(:oauth_client, Trigger.OAuthClient, foreign_key: :oauth_client_id, define_field: false, type: :string)
    belongs_to(:blocked_by, Trigger.User, foreign_key: :blocked_by_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end