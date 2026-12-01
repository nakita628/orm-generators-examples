defmodule Formbricks.DashboardPage do
  @moduledoc """
  A Dashboard page (ENG-7467): a tab of a dashboard. Every dashboard has at least one. A page can be
  limited to selected teams; with no limit it is open to everyone who can open its dashboard. Limits
  bind Dashboard Viewers only and are enforced in SpiceDB (ADR-0060).

  @property order - Sort key of the tab, ascending
  @property teamLimited - Whether the page is limited to its `teamLimits` teams. Stays true when the
  page is limited to no team, as when its last limited team is deleted: such a
  page is open to no Dashboard Viewer, never reopened to all of them.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          name: String.t(),
          order: integer(),
          team_limited: boolean(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          dashboard: Formbricks.Dashboard.t() | nil,
          widgets: [Formbricks.DashboardWidget.t()],
          team_limits: [Formbricks.DashboardPageTeam.t()]
        }

  schema "DashboardPage" do
    field(:id, :string, primary_key: true)
    field(:name, :string)
    field(:order, :integer, default: 0)
    field(:team_limited, :boolean, default: false, source: :teamLimited)
    field(:dashboard_id, :string, source: :dashboardId)
    belongs_to(:dashboard, Formbricks.Dashboard, foreign_key: :dashboard_id, define_field: false, type: :string)
    has_many(:widgets, Formbricks.DashboardWidget, foreign_key: :page_id, references: :id)
    has_many(:team_limits, Formbricks.DashboardPageTeam, foreign_key: :page_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end