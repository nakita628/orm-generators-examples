defmodule LangWatch.PrivateModelEndpointBinding do
  @moduledoc """
  A hostname an organization bound to one of its own private endpoints (ADR-203). The endpoint
  is a plain column: the owning service removes the bindings with the endpoint.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          organization_id: String.t(),
          endpoint_id: String.t(),
          hostname: String.t(),
          created_by_id: String.t() | nil,
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  schema "PrivateModelEndpointBinding" do
    field(:id, :string, primary_key: true)
    field(:organization_id, :string, source: :organizationId)
    field(:endpoint_id, :string, source: :endpointId)
    field(:hostname, :string)
    field(:created_by_id, :string, source: :createdById)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end