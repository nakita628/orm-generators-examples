defmodule Plunk.MfaRecoveryCode do
  @moduledoc """
  Single-use codes for signing in without the second factor. Stored as an HMAC keyed with
  TWO_FACTOR_ENCRYPTION_KEY: the codes are random and high-entropy, so a fast keyed hash is safe
  and lets a submitted code be found with one indexed lookup.
  """

  use Ecto.Schema

  @primary_key {:id, :string, autogenerate: {Ecto.UUID, :generate, []}}
  @foreign_key_type :string
  @timestamps_opts [type: Plunk.PrismaDateTime, autogenerate: {Plunk.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          code_hash: String.t(),
          used_at: DateTime.t() | nil,
          inserted_at: DateTime.t(),
          user: Plunk.User.t() | nil
        }

  schema "mfa_recovery_codes" do
    field(:code_hash, :string, source: :codeHash)
    field(:used_at, Plunk.PrismaDateTime, source: :usedAt)
    field(:user_id, :string, source: :userId)
    belongs_to(:user, Plunk.User, foreign_key: :user_id, define_field: false)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end