# One member's own placement of a board in a product sidebar, over its shared home (ADR-003).
#
# homeProduct:: The sidebar the placement is in: llm-ops or me (Coding agents).
# placement:: "added" lists the board there for the member; "removed" leaves it out. The last write wins.
class DashboardSidebarPlacement < ApplicationRecord
  self.table_name = "DashboardSidebarPlacement"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { Nanoid.generate }
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :userId, presence: true, uniqueness: { scope: [ :organizationId, :homeProduct, :dashboardId ] }
  validates :organizationId, presence: true
  validates :homeProduct, presence: true
  validates :dashboardId, presence: true
  validates :placement, presence: true
end
