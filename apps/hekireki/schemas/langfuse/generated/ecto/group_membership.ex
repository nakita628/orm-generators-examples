defmodule Langfuse.GroupMembership do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Langfuse.PrismaDateTime, autogenerate: {Langfuse.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          inserted_at: DateTime.t(),
          group: Langfuse.Group.t() | nil,
          organization_membership: Langfuse.OrganizationMembership.t() | nil
        }

  schema "group_memberships" do
    field(:id, :string, primary_key: true)
    belongs_to(:group, Langfuse.Group, foreign_key: :group_id, type: :string)
    belongs_to(:organization_membership, Langfuse.OrganizationMembership, foreign_key: :org_membership_id, type: :string)
    timestamps(inserted_at_source: :created_at, updated_at: false)
  end
end