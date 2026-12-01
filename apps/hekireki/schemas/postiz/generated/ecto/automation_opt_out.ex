defmodule Postiz.AutomationOptOut do
  use Ecto.Schema

  @primary_key {:id, :string, autogenerate: {Ecto.UUID, :generate, []}}
  @foreign_key_type :string
  @timestamps_opts [type: Postiz.PrismaDateTime, autogenerate: {Postiz.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          platform: String.t(),
          account_id: String.t(),
          sender_id: String.t(),
          inserted_at: DateTime.t()
        }

  schema "AutomationOptOut" do
    field(:platform, :string)
    field(:account_id, :string, source: :accountId)
    field(:sender_id, :string, source: :senderId)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end