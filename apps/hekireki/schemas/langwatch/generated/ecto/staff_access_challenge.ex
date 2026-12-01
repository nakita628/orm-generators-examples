defmodule LangWatch.StaffAccessChallenge do
  @moduledoc """
  A single-use WebAuthn challenge staff access issued to one person, for one purpose.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          user_id: String.t(),
          purpose: String.t(),
          challenge: String.t(),
          expires_at: DateTime.t(),
          used_at: DateTime.t() | nil,
          inserted_at: DateTime.t()
        }

  schema "StaffAccessChallenge" do
    field(:id, :string, primary_key: true)
    field(:user_id, :string, source: :userId)
    field(:purpose, :string)
    field(:challenge, :string)
    field(:expires_at, LangWatch.PrismaDateTime, source: :expiresAt)
    field(:used_at, LangWatch.PrismaDateTime, source: :usedAt)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end