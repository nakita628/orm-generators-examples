defmodule Linkwarden.Account do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Linkwarden.PrismaDateTime, autogenerate: {Linkwarden.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          type: String.t(),
          provider: String.t(),
          provider_account_id: String.t(),
          refresh_token: String.t() | nil,
          access_token: String.t() | nil,
          scope: String.t() | nil,
          id_token: String.t() | nil,
          access_token_expires_at: DateTime.t() | nil,
          refresh_token_expires_at: DateTime.t() | nil,
          password: String.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          user: Linkwarden.User.t() | nil
        }

  schema "Account" do
    field(:id, :string, primary_key: true)
    field(:type, :string, default: "oauth")
    field(:provider, :string)
    field(:provider_account_id, :string, source: :providerAccountId)
    field(:refresh_token, :string)
    field(:access_token, :string)
    field(:scope, :string)
    field(:id_token, :string)
    field(:access_token_expires_at, Linkwarden.PrismaDateTime, source: :accessTokenExpiresAt)
    field(:refresh_token_expires_at, Linkwarden.PrismaDateTime, source: :refreshTokenExpiresAt)
    field(:password, :string)
    field(:user_id, :id, source: :userId)
    belongs_to(:user, Linkwarden.User, foreign_key: :user_id, define_field: false)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end