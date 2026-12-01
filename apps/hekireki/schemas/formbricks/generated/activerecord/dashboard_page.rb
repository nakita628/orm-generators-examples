# A Dashboard page (ENG-7467): a tab of a dashboard. Every dashboard has at least one. A page can be
# limited to selected teams; with no limit it is open to everyone who can open its dashboard. Limits
# bind Dashboard Viewers only and are enforced in SpiceDB (ADR-0060).
#
# @property order - Sort key of the tab, ascending
# @property teamLimited - Whether the page is limited to its `teamLimits` teams. Stays true when the
# page is limited to no team, as when its last limited team is deleted: such a
# page is open to no Dashboard Viewer, never reopened to all of them.
class DashboardPage < ApplicationRecord
  self.table_name = "DashboardPage"
  self.implicit_order_column = "created_at"

  attribute :id, default: -> { Cuid.generate }
  attribute :order, default: 0
  attribute :teamLimited, default: false

  validates :name, presence: true

  belongs_to :dashboard, foreign_key: "dashboardId", inverse_of: :pages
  has_many :widgets, class_name: "DashboardWidget", foreign_key: "pageId", inverse_of: :page, dependent: :destroy
  has_many :team_limits, class_name: "DashboardPageTeam", foreign_key: "pageId", inverse_of: :page, dependent: :destroy
end
