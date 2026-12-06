defmodule Rallly.ContactGroupMember do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Rallly.PrismaDateTime, autogenerate: {Rallly.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          group_id: String.t(),
          contact_id: String.t(),
          inserted_at: DateTime.t(),
          group: Rallly.ContactGroup.t() | nil,
          contact: Rallly.Contact.t() | nil
        }

  schema "contact_group_members" do
    field(:group_id, :string, primary_key: true)
    field(:contact_id, :string, primary_key: true)
    belongs_to(:group, Rallly.ContactGroup, foreign_key: :group_id, define_field: false, type: :string)
    belongs_to(:contact, Rallly.Contact, foreign_key: :contact_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :created_at, updated_at: false)
  end
end