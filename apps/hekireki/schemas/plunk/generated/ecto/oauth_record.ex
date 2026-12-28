defmodule Plunk.OauthRecord do
  @moduledoc """
  What the OAuth server behind the hosted MCP endpoint stores: clients, grants, codes and tokens.
  `id` is "<model>:<sha256 of the token or id>", so a copy of this table contains no usable token.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Plunk.PrismaDateTime, autogenerate: {Plunk.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          model: String.t(),
          payload: map() | list() | String.t() | number() | boolean(),
          grant_id: String.t() | nil,
          expires_at: DateTime.t() | nil,
          consumed_at: DateTime.t() | nil,
          inserted_at: DateTime.t()
        }

  schema "oauth_records" do
    field(:id, :string, primary_key: true)
    field(:model, :string)
    field(:payload, Plunk.PrismaJson)
    field(:grant_id, :string, source: :grantId)
    field(:expires_at, Plunk.PrismaDateTime, source: :expiresAt)
    field(:consumed_at, Plunk.PrismaDateTime, source: :consumedAt)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end