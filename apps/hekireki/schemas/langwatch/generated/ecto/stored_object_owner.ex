defmodule LangWatch.StoredObjectOwner do
  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          tenant_id: String.t(),
          object_id: String.t(),
          owner_kind: String.t(),
          owner_id: String.t(),
          retain_until: DateTime.t() | nil,
          created_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  schema "StoredObjectOwner" do
    field(:tenant_id, :string, primary_key: true, source: :tenantId)
    field(:object_id, :string, primary_key: true, source: :objectId)
    field(:owner_kind, :string, primary_key: true, source: :ownerKind)
    field(:owner_id, :string, primary_key: true, source: :ownerId)
    field(:retain_until, LangWatch.PrismaDateTime, source: :retainUntil)
    field(:created_at, LangWatch.PrismaDateTime, source: :createdAt)
    timestamps(inserted_at: false, updated_at_source: :updatedAt)
  end
end