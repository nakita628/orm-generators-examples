defmodule Plunk.ApiKey do
  @moduledoc """
  A secret API key. Only the sha256 of the key is stored; the key itself is shown once. Rows are
  never deleted: revoked keys keep who revoked them and why, and requests and emails point here.
  """

  use Ecto.Schema

  @primary_key {:id, :string, autogenerate: {Ecto.UUID, :generate, []}}
  @foreign_key_type :string
  @timestamps_opts [type: Plunk.PrismaDateTime, autogenerate: {Plunk.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          name: String.t(),
          hash: String.t(),
          last_four: String.t(),
          format: atom(),
          full_access: boolean(),
          permissions: map() | list() | String.t() | number() | boolean(),
          domain_restricted: boolean(),
          expires_at: DateTime.t() | nil,
          expiry_warned_at: DateTime.t() | nil,
          created_by_email: String.t() | nil,
          last_used_at: DateTime.t() | nil,
          revoked_at: DateTime.t() | nil,
          revoked_by_email: String.t() | nil,
          revoke_reason: String.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          project: Plunk.Project.t() | nil,
          created_by: Plunk.User.t() | nil,
          revoked_by: Plunk.User.t() | nil,
          replaced_by: Plunk.ApiKey.t() | nil,
          replaces: Plunk.ApiKey.t() | nil,
          domains: [Plunk.ApiKeyDomain.t()]
        }

  schema "api_keys" do
    field(:name, :string)
    field(:hash, :string)
    field(:last_four, :string, source: :lastFour)
    field(:format, Ecto.Enum, values: [:LEGACY, :V1])
    # fullAccess ignores `permissions` and includes future resources. Otherwise `permissions` maps
    # resource -> "read" | "write"; a missing resource means no access.
    field(:full_access, :boolean, default: true, source: :fullAccess)
    field(:permissions, Plunk.PrismaJson, default: %{})
    # A separate flag so deleting the last allowed domain blocks the key instead of opening it up
    field(:domain_restricted, :boolean, default: false, source: :domainRestricted)
    field(:expires_at, Plunk.PrismaDateTime, source: :expiresAt)
    field(:expiry_warned_at, Plunk.PrismaDateTime, source: :expiryWarnedAt)
    field(:created_by_email, :string, source: :createdByEmail)
    field(:last_used_at, Plunk.PrismaDateTime, source: :lastUsedAt)
    field(:revoked_at, Plunk.PrismaDateTime, source: :revokedAt)
    field(:revoked_by_email, :string, source: :revokedByEmail)
    field(:revoke_reason, :string, source: :revokeReason)
    field(:project_id, :string, source: :projectId)
    field(:created_by_id, :string, source: :createdById)
    field(:revoked_by_id, :string, source: :revokedById)
    # Set on the old key when it is rolled
    field(:replaced_by_id, :string, source: :replacedById)
    belongs_to(:project, Plunk.Project, foreign_key: :project_id, define_field: false)
    belongs_to(:created_by, Plunk.User, foreign_key: :created_by_id, define_field: false)
    belongs_to(:revoked_by, Plunk.User, foreign_key: :revoked_by_id, define_field: false)
    belongs_to(:replaced_by, Plunk.ApiKey, foreign_key: :replaced_by_id, define_field: false)
    has_one(:replaces, Plunk.ApiKey, foreign_key: :replaced_by_id)
    has_many(:domains, Plunk.ApiKeyDomain, foreign_key: :api_key_id)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end