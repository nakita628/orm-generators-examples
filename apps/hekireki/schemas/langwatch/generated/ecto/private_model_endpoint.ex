defmodule LangWatch.PrivateModelEndpoint do
  @moduledoc """
  A private endpoint staff registered for one organization (ADR-203): the exact addresses of a
  PrivateLink endpoint's interfaces and the one port it serves. Owned by model-provider.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          organization_id: String.t(),
          name: String.t(),
          region: String.t(),
          addresses: [String.t()],
          port: integer(),
          created_by_id: String.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  schema "PrivateModelEndpoint" do
    field(:id, :string, primary_key: true)
    field(:organization_id, :string, source: :organizationId)
    field(:name, :string)
    field(:region, :string)
    field(:addresses, {:array, :string})
    field(:port, :integer)
    field(:created_by_id, :string, source: :createdById)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end