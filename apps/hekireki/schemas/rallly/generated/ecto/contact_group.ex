defmodule Rallly.ContactGroup do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Rallly.PrismaDateTime, autogenerate: {Rallly.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          name: String.t(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          space: Rallly.Space.t() | nil,
          members: [Rallly.ContactGroupMember.t()]
        }

  schema "contact_groups" do
    field(:id, :string, primary_key: true)
    field(:name, :string)
    belongs_to(:space, Rallly.Space, foreign_key: :space_id, type: :string)
    has_many(:members, Rallly.ContactGroupMember, foreign_key: :group_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end