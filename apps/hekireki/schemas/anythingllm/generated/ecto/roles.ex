defmodule AnythingLLM.Roles do
  use Ecto.Schema

  @primary_key {:id, :id, autogenerate: true}
  @timestamps_opts [type: AnythingLLM.PrismaDateTime, autogenerate: {AnythingLLM.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: integer(),
          name: String.t(),
          label: String.t(),
          permissions: String.t(),
          last_updated_at: DateTime.t(),
          inserted_at: DateTime.t()
        }

  schema "roles" do
    field(:name, :string)
    field(:label, :string)
    field(:permissions, :string, default: "[]")
    field(:last_updated_at, AnythingLLM.PrismaDateTime, autogenerate: true, source: :lastUpdatedAt)
    timestamps(inserted_at_source: :createdAt, updated_at: false)
  end
end