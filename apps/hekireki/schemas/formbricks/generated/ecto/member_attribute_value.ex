defmodule Formbricks.MemberAttributeValue do
  @moduledoc """
  One value of one Member attribute for one membership. A member holds several values for a key as
  several rows ("Sweden", "Norway"). Deleted with the membership or the key.

  @property value - Stored as entered (trimmed). Matching ignores case and surrounding spaces.
  @property normalizedValue - `lower(trim(value))`, unique per member and key, so "sweden" next to
  "Sweden" is one value
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          user_id: String.t(),
          organization_id: String.t(),
          value: String.t(),
          normalized_value: String.t(),
          inserted_at: DateTime.t(),
          attribute_key: Formbricks.MemberAttributeKey.t() | nil
        }

  schema "MemberAttributeValue" do
    field(:id, :string, primary_key: true)
    field(:user_id, :string, source: :userId)
    field(:organization_id, :string, source: :organizationId)
    field(:value, :string)
    field(:normalized_value, :string, source: :normalizedValue)
    field(:attribute_key_id, :string, source: :attributeKeyId)
    belongs_to(:attribute_key, Formbricks.MemberAttributeKey, foreign_key: :attribute_key_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :created_at, updated_at: false)
  end
end