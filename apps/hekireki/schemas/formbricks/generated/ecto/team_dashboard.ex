defmodule Formbricks.TeamDashboard do
  @moduledoc """
  One dashboard a team's Dashboard Viewers are limited to. Only dashboards of the team's workspaces
  count: a row whose dashboard's workspace no longer grants the team is ignored by SpiceDB (ADR-0060)
  and removed when that grant is removed.
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          team_id: String.t(),
          dashboard_id: String.t(),
          inserted_at: DateTime.t(),
          team: Formbricks.Team.t() | nil,
          dashboard: Formbricks.Dashboard.t() | nil
        }

  schema "TeamDashboard" do
    field(:team_id, :string, primary_key: true, source: :teamId)
    field(:dashboard_id, :string, primary_key: true, source: :dashboardId)
    belongs_to(:team, Formbricks.Team, foreign_key: :team_id, define_field: false, type: :string)
    belongs_to(:dashboard, Formbricks.Dashboard, foreign_key: :dashboard_id, define_field: false, type: :string)
    timestamps(inserted_at_source: :created_at, updated_at: false)
  end
end