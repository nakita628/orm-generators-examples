defmodule Linkwarden.Session do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Linkwarden.PrismaDateTime, autogenerate: {Linkwarden.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          token: String.t(),
          expires_at: DateTime.t(),
          ip_address: String.t() | nil,
          user_agent: String.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          user: Linkwarden.User.t() | nil
        }

  schema "Session" do
    field(:id, :string, primary_key: true)
    field(:token, :string)
    field(:expires_at, Linkwarden.PrismaDateTime, source: :expiresAt)
    field(:ip_address, :string, source: :ipAddress)
    field(:user_agent, :string, source: :userAgent)
    field(:user_id, :id, source: :userId)
    belongs_to(:user, Linkwarden.User, foreign_key: :user_id, define_field: false)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end