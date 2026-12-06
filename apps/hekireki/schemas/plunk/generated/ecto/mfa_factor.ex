defmodule Plunk.MfaFactor do
  @moduledoc """
  A second factor a user signs in with. Kept off the User row because UserService caches whole
  users in Redis, and secrets must not be copied there. One row per factor, so passkeys can be
  added later as another type with their own columns.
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
          verified_at: DateTime.t() | nil,
          last_used_at: DateTime.t() | nil,
          inserted_at: DateTime.t(),
          user: Plunk.User.t() | nil
        }

  schema "mfa_factors" do
    field(:type, Ecto.Enum, values: [:TOTP])
    field(:secret, :string)
    field(:last_used_step, :integer, source: :lastUsedStep)
    field(:verified_at, Plunk.PrismaDateTime, source: :verifiedAt)
    field(:last_used_at, Plunk.PrismaDateTime, source: :lastUsedAt)
    field(:user_id, :string, source: :userId)
    belongs_to(:user, Plunk.User, foreign_key: :user_id, define_field: false)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end