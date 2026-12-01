# Represents a team within an organization.
# Enables group-based access control and collaboration.
#
# @property id - Unique identifier for the team
# @property name - Display name of the team
# @property organization - The parent organization
# @property teamUsers - Users who are part of this team
# @property workspaceTeams - Workspaces this team has access to
#
# dashboard_limits:: The dashboards this team's Dashboard Viewers are limited to (ENG-7469). None means every dashboard
#   of the team's workspaces. A limit only narrows the team's own workspace grant (D5).
# dashboardLimited:: Whether the team's Dashboard Viewers are limited to `dashboardLimits` (ENG-7469). Set only by the
#   limits write, never by a cascade: a team whose selected dashboards are all deleted stays limited and
#   reaches no dashboard, rather than silently widening to every dashboard (fail closed).
class Team < ApplicationRecord
  self.table_name = "Team"
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }
  attribute :dashboardLimited, default: false

  validates :name, presence: true, uniqueness: { scope: :organizationId }

  belongs_to :organization, foreign_key: "organizationId", inverse_of: :teams
  has_many :team_users, foreign_key: "teamId", inverse_of: :team, dependent: :destroy
  has_many :workspace_teams, foreign_key: "teamId", inverse_of: :team, dependent: :destroy
  has_many :dashboard_limits, class_name: "TeamDashboard", foreign_key: "teamId", inverse_of: :team, dependent: :destroy
  has_many :page_limits, class_name: "DashboardPageTeam", foreign_key: "teamId", inverse_of: :team, dependent: :destroy
end
