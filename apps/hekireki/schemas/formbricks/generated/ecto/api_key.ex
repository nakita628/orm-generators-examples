defmodule Formbricks.ApiKey do
  @moduledoc """
  Represents enhanced API authentication keys with organization-level ownership.
  Used for authenticating API requests to Formbricks with more granular permissions.

  @property id - Unique identifier for the API key
  @property label - Optional descriptive name for the key
  @property hashedKey - Securely stored API key
  @property organization - The organization this key belongs to
  @property creator - User who created this key; null for keys migrated from the legacy table and
  once the creator's account is deleted (the key itself stays: it belongs to the organization)
  @property lastUsedAt - Timestamp of last usage
  @property apiKeyWorkspaces - Workspaces this key has access to
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          last_used_at: DateTime.t() | nil,
          label: String.t(),
          hashed_key: String.t(),
          lookup_hash: String.t() | nil,
          organization_access: map() | list() | String.t() | number() | boolean(),
          inserted_at: DateTime.t(),
          creator: Formbricks.User.t() | nil,
          organization: Formbricks.Organization.t() | nil,
          api_key_workspaces: [Formbricks.ApiKeyWorkspace.t()]
        }

  schema "ApiKey" do
    field(:id, :string, primary_key: true)
    field(:last_used_at, Formbricks.PrismaDateTime, source: :lastUsedAt)
    field(:label, :string)
    field(:hashed_key, :string, source: :hashedKey)
    field(:lookup_hash, :string, source: :lookupHash)
    # [OrganizationAccess]
    field(:organization_access, Formbricks.PrismaJson, default: %{}, source: :organizationAccess)
    field(:created_by, :string, source: :createdBy)
    field(:organization_id, :string, source: :organizationId)
    belongs_to(:creator, Formbricks.User, foreign_key: :created_by, define_field: false, type: :string)
    belongs_to(:organization, Formbricks.Organization, foreign_key: :organization_id, define_field: false, type: :string)
    has_many(:api_key_workspaces, Formbricks.ApiKeyWorkspace, foreign_key: :api_key_id, references: :id)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end