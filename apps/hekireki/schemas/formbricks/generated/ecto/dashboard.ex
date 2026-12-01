defmodule Formbricks.Dashboard do
  @moduledoc """
  Represents a dashboard containing multiple charts.
  Dashboards aggregate analytics insights at the workspace level.

  @property id - Unique identifier for the dashboard
  @property name - Display name of the dashboard
  @property workspace - The workspace this dashboard belongs to
  @property widgets - Charts on this dashboard
  @property filters - The dashboard filters pinned to its top bar, in order: `{ id, field, operator, label }`,
  at most 10 (ADR-0026). Each viewer's picks live in their own browser, not here.
  @property createdBy - User who created the dashboard
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          name: String.t(),
          filters: map() | list() | String.t() | number() | boolean(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          workspace: Formbricks.Workspace.t() | nil,
          creator: Formbricks.User.t() | nil,
          widgets: [Formbricks.DashboardWidget.t()],
          pages: [Formbricks.DashboardPage.t()],
          team_limits: [Formbricks.TeamDashboard.t()]
        }

  schema "Dashboard" do
    field(:id, :string, primary_key: true)
    field(:name, :string)
    field(:filters, Formbricks.PrismaJson, default: [])
    field(:workspace_id, :string, source: :workspaceId)
    field(:created_by, :string, source: :createdBy)
    belongs_to(:workspace, Formbricks.Workspace, foreign_key: :workspace_id, define_field: false, type: :string)
    belongs_to(:creator, Formbricks.User, foreign_key: :created_by, define_field: false, type: :string)
    has_many(:widgets, Formbricks.DashboardWidget, foreign_key: :dashboard_id, references: :id)
    has_many(:pages, Formbricks.DashboardPage, foreign_key: :dashboard_id, references: :id)
    has_many(:team_limits, Formbricks.TeamDashboard, foreign_key: :dashboard_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end