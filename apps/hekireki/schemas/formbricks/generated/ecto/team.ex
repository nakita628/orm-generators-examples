defmodule Formbricks.Team do
  @moduledoc """
  Represents a team within an organization.
  Enables group-based access control and collaboration.

  @property id - Unique identifier for the team
  @property name - Display name of the team
  @property organization - The parent organization
  @property teamUsers - Users who are part of this team
  @property workspaceTeams - Workspaces this team has access to
  """

  use Ecto.Schema

  @primary_key false
  @timestamps_opts [type: Formbricks.PrismaDateTime, autogenerate: {Formbricks.PrismaDateTime, :autogenerate, []}]

  @type t :: %__MODULE__{
          id: String.t(),
          name: String.t(),
          dashboard_limited: boolean(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t(),
          organization: Formbricks.Organization.t() | nil,
          team_users: [Formbricks.TeamUser.t()],
          workspace_teams: [Formbricks.WorkspaceTeam.t()],
          dashboard_limits: [Formbricks.TeamDashboard.t()],
          page_limits: [Formbricks.DashboardPageTeam.t()]
        }

  schema "Team" do
    field(:id, :string, primary_key: true)
    field(:name, :string)
    # Whether the team's Dashboard Viewers are limited to `dashboardLimits` (ENG-7469). Set only by the
    # limits write, never by a cascade: a team whose selected dashboards are all deleted stays limited and
    # reaches no dashboard, rather than silently widening to every dashboard (fail closed).
    field(:dashboard_limited, :boolean, default: false, source: :dashboardLimited)
    field(:organization_id, :string, source: :organizationId)
    belongs_to(:organization, Formbricks.Organization, foreign_key: :organization_id, define_field: false, type: :string)
    has_many(:team_users, Formbricks.TeamUser, foreign_key: :team_id, references: :id)
    has_many(:workspace_teams, Formbricks.WorkspaceTeam, foreign_key: :team_id, references: :id)
    # The dashboards this team's Dashboard Viewers are limited to (ENG-7469). None means every dashboard
    # of the team's workspaces. A limit only narrows the team's own workspace grant (D5).
    has_many(:dashboard_limits, Formbricks.TeamDashboard, foreign_key: :team_id, references: :id)
    has_many(:page_limits, Formbricks.DashboardPageTeam, foreign_key: :team_id, references: :id)
    timestamps(inserted_at_source: :created_at)
  end
end