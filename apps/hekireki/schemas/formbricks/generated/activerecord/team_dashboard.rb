# One dashboard a team's Dashboard Viewers are limited to. Only dashboards of the team's workspaces
# count: a row whose dashboard's workspace no longer grants the team is ignored by SpiceDB (ADR-0060)
# and removed when that grant is removed.
class TeamDashboard < ApplicationRecord
  self.table_name = "TeamDashboard"
  self.primary_key = %w[teamId dashboardId]

  belongs_to :team, foreign_key: "teamId", inverse_of: :dashboard_limits
  belongs_to :dashboard, foreign_key: "dashboardId", inverse_of: :team_limits
end
