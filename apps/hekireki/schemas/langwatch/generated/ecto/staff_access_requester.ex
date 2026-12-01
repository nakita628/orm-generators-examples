defmodule LangWatch.StaffAccessRequester do
  @moduledoc """
  An operator's enrolled coding agent (ADR-202, staff-access module). Its key `lwsr_<lookupId>_<secret>`
  can only create, poll, redeem and end its own staff access requests; the secret is stored as its SHA-256 hash.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          owner_user_id: String.t(),
          name: String.t(),
          lookup_id: String.t(),
          hashed_secret: String.t(),
          expires_at: DateTime.t(),
          revoked_at: DateTime.t() | nil,
          last_used_at: DateTime.t() | nil,
          inserted_at: DateTime.t()
        }

  schema "StaffAccessRequester" do
    field(:id, :string, primary_key: true)
    field(:owner_user_id, :string, source: :ownerUserId)
    field(:name, :string)
    field(:lookup_id, :string, source: :lookupId)
    field(:hashed_secret, :string, source: :hashedSecret)
    field(:expires_at, LangWatch.PrismaDateTime, source: :expiresAt)
    field(:revoked_at, LangWatch.PrismaDateTime, source: :revokedAt)
    field(:last_used_at, LangWatch.PrismaDateTime, source: :lastUsedAt)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end