defmodule Plunk.User do
  use Ecto.Schema

  @primary_key {:id, :string, autogenerate: {Ecto.UUID, :generate, []}}
  @foreign_key_type :string
  @timestamps_opts [type: Plunk.PrismaDateTime, autogenerate: {Plunk.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          email: String.t(),
          password: String.t() | nil,
          type: atom(),
          email_verified: boolean(),
          terms_accepted_at: DateTime.t() | nil,
          terms_version: String.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          memberships: [Plunk.Membership.t()],
          mfa_factors: [Plunk.MfaFactor.t()],
          mfa_recovery_codes: [Plunk.MfaRecoveryCode.t()],
          api_keys_created: [Plunk.ApiKey.t()],
          api_keys_revoked: [Plunk.ApiKey.t()],
          mcp_connections: [Plunk.McpConnection.t()]
        }

  schema "users" do
    field(:email, :string)
    field(:password, :string)
    field(:type, Ecto.Enum, values: [:PASSWORD, :GOOGLE_OAUTH, :GITHUB_OAUTH, :AUTHENTIK_OAUTH])
    field(:email_verified, :boolean, default: false, source: :emailVerified)
    field(:terms_accepted_at, Plunk.PrismaDateTime, source: :termsAcceptedAt)
    field(:terms_version, :string, source: :termsVersion)
    has_many(:memberships, Plunk.Membership, foreign_key: :user_id)
    has_many(:mfa_factors, Plunk.MfaFactor, foreign_key: :user_id)
    has_many(:mfa_recovery_codes, Plunk.MfaRecoveryCode, foreign_key: :user_id)
    has_many(:api_keys_created, Plunk.ApiKey, foreign_key: :created_by_id)
    has_many(:api_keys_revoked, Plunk.ApiKey, foreign_key: :revoked_by_id)
    has_many(:mcp_connections, Plunk.McpConnection, foreign_key: :user_id)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end