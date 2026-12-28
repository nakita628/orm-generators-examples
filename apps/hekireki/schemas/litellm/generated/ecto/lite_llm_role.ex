defmodule LiteLLM.LiteLLMRole do
  use Ecto.Schema

  @primary_key {:id, :string, autogenerate: {Ecto.UUID, :generate, []}, source: :role_id}
  @foreign_key_type :string
  @timestamps_opts [type: LiteLLM.PrismaDateTime, autogenerate: {LiteLLM.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          name: String.t(),
          description: String.t(),
          permissions: [String.t()],
          version: integer(),
          created_by: String.t(),
          updated_at: DateTime.t(),
          updated_by: String.t(),
          inserted_at: DateTime.t()
        }

  schema "LiteLLM_Role" do
    field(:name, :string)
    field(:description, :string, default: "")
    field(:permissions, {:array, :string})
    field(:version, :integer, default: 1)
    field(:created_by, :string)
    field(:updated_at, LiteLLM.PrismaDateTime, autogenerate: true)
    field(:updated_by, :string)
    timestamps(inserted_at_source: :created_at, updated_at: false)
  end
end