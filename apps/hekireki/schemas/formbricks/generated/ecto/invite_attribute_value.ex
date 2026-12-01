defmodule Formbricks.InviteAttributeValue do
  @moduledoc """
  Member attribute values an invite carries. Copied onto the membership when the person accepts.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          value: String.t(),
          normalized_value: String.t(),
          inserted_at: DateTime.t(),
          invite: Formbricks.Invite.t() | nil,
          attribute_key: Formbricks.MemberAttributeKey.t() | nil
        }

  schema "InviteAttributeValue" do
    field(:id, :string, primary_key: true)
    field(:value, :string)
    field(:normalized_value, :string, source: :normalizedValue)
    field(:invite_id, :string, source: :inviteId)
    field(:attribute_key_id, :string, source: :attributeKeyId)
    belongs_to(:invite, Formbricks.Invite, foreign_key: :invite_id, define_field: false, type: :string)
    belongs_to(:attribute_key, Formbricks.MemberAttributeKey, foreign_key: :attribute_key_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :created_at, updated_at: false)
  end
end