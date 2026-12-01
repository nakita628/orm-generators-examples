defmodule Postiz.Automation do
  use Ecto.Schema

  @primary_key {:id, :string, autogenerate: {Ecto.UUID, :generate, []}}
  @foreign_key_type :string
  @timestamps_opts [type: Postiz.PrismaDateTime, autogenerate: {Postiz.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          name: String.t(),
          platform: String.t(),
          data: String.t(),
          channels: [String.t()],
          activated: boolean(),
          deleted_at: DateTime.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          organization: Postiz.Organization.t() | nil,
          runs: [Postiz.AutomationRun.t()]
        }

  schema "Automation" do
    field(:name, :string)
    field(:platform, :string)
    field(:data, :string)
    field(:channels, {:array, :string})
    field(:activated, :boolean, default: true)
    field(:deleted_at, Postiz.PrismaDateTime, source: :deletedAt)
    field(:organization_id, :string, source: :organizationId)
    belongs_to(:organization, Postiz.Organization, foreign_key: :organization_id, define_field: false)
    has_many(:runs, Postiz.AutomationRun, foreign_key: :automation_id)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end