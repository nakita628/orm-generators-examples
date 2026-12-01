# One team a Dashboard page is limited to.
class DashboardPageTeam < ApplicationRecord
  self.table_name = "DashboardPageTeam"
  self.primary_key = %w[pageId teamId]

  belongs_to :page, class_name: "DashboardPage", foreign_key: "pageId", inverse_of: :team_limits
  belongs_to :team, foreign_key: "teamId", inverse_of: :page_limits
end
