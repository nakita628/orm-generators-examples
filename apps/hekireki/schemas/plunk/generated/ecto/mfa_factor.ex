defmodule Plunk.MfaFactor do
  @moduledoc """
  A second factor a user signs in with. Kept off the User row because UserService caches whole
  users in Redis, and secrets must not be copied there. One row per factor: at most one
  authenticator app, and any number of passkeys.
  """

  use Ecto.Schema

  @primary_key {:id, :string, autogenerate: {Ecto.UUID, :generate, []}}
  @foreign_key_type :string
  @timestamps_opts [type: Plunk.PrismaDateTime, autogenerate: {Plunk.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          type: atom(),
          secret: String.t() | nil,
          last_used_step: integer() | nil,
          credential_id: String.t() | nil,
          public_key: binary() | nil,
          counter: integer() | nil,
          transports: [String.t()],
          name: String.t() | nil,
          verified_at: DateTime.t() | nil,
          last_used_at: DateTime.t() | nil,
          inserted_at: DateTime.t(),
          user: Plunk.User.t() | nil
        }

  schema "mfa_factors" do
    field(:type, Ecto.Enum, values: [:TOTP, :PASSKEY])
    field(:secret, :string)
    field(:last_used_step, :integer, source: :lastUsedStep)
    field(:credential_id, :string, source: :credentialId)
    field(:public_key, :binary, source: :publicKey)
    field(:counter, :integer)
    field(:transports, {:array, :string})
    field(:name, :string)
    field(:verified_at, Plunk.PrismaDateTime, source: :verifiedAt)
    field(:last_used_at, Plunk.PrismaDateTime, source: :lastUsedAt)
    field(:user_id, :string, source: :userId)
    belongs_to(:user, Plunk.User, foreign_key: :user_id, define_field: false)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end