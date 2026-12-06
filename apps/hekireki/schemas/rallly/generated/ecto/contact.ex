defmodule Rallly.Contact do
  @moduledoc """
  A person outside the space that its members invite to polls. One row per
  address per space: the address book belongs to the space, not to the
  member who added the contact.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Rallly.PrismaDateTime, autogenerate: {Rallly.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          email: String.t(),
          name: String.t() | nil,
          source: String.t(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          space: Rallly.Space.t() | nil,
          created_by: Rallly.User.t() | nil,
          groups: [Rallly.ContactGroupMember.t()]
        }

  schema "contacts" do
    field(:id, :string, primary_key: true)
    field(:email, :string)
    field(:name, :string)
    # How the contact came to exist (`manual`, `import`, `invite`, `response`); validated by the feature schema, not a DB enum, so the vocabulary grows without migrations
    field(:source, :string)
    belongs_to(:space, Rallly.Space, foreign_key: :space_id, type: :string)
    # The member whose action created the contact. Attribution only, never a visibility scope; cleared when that member's account is deleted so the contact outlives them
    belongs_to(:created_by, Rallly.User, foreign_key: :created_by_id, type: :string)
    has_many(:groups, Rallly.ContactGroupMember, foreign_key: :contact_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end