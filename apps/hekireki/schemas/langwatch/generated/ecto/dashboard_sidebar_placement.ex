defmodule LangWatch.DashboardSidebarPlacement do
  @moduledoc """
  One member's own placement of a board in a product sidebar, over its shared home (ADR-003).
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: LangWatch.PrismaDateTime, autogenerate: {LangWatch.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          user_id: String.t(),
          organization_id: String.t(),
          home_product: String.t(),
          dashboard_id: String.t(),
          placement: String.t(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  schema "DashboardSidebarPlacement" do
    field(:id, :string, primary_key: true)
    field(:user_id, :string, source: :userId)
    field(:organization_id, :string, source: :organizationId)
    # The sidebar the placement is in: llm-ops or me (Coding agents).
    field(:home_product, :string, source: :homeProduct)
    field(:dashboard_id, :string, source: :dashboardId)
    # "added" lists the board there for the member; "removed" leaves it out. The last write wins.
    field(:placement, :string)
    timestamps(inserted_at_source: :createdAt, updated_at_source: :updatedAt)
  end
end