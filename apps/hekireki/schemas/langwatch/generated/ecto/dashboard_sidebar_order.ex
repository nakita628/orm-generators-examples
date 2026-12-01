defmodule LangWatch.DashboardSidebarOrder do
  @moduledoc """
  One member's own order of a product sidebar's Dashboards section in one organization.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          user_id: String.t(),
          organization_id: String.t(),
          home_product: String.t(),
          dashboard_ids: [String.t()],
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  schema "DashboardSidebarOrder" do
    field(:id, :string, primary_key: true)
    field(:user_id, :string, source: :userId)
    field(:organization_id, :string, source: :organizationId)
    # The product whose sidebar section this orders: llm-ops, me, gateway or governance.
    field(:home_product, :string, source: :homeProduct)
    # Board ids in the member's order; a board not named lists after them, by name.
    field(:dashboard_ids, {:array, :string}, source: :dashboardIds)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end