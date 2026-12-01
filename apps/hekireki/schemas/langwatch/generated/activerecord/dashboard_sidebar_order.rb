# One member's own order of a product sidebar's Dashboards section in one organization.
#
# homeProduct:: The product whose sidebar section this orders: llm-ops, me, gateway or governance.
# dashboardIds:: Board ids in the member's order; a board not named lists after them, by name.
class DashboardSidebarOrder < ApplicationRecord
  self.table_name = "DashboardSidebarOrder"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { Nanoid.generate }
  attribute :dashboardIds, default: -> { [] }
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  validates :userId, presence: true, uniqueness: { scope: [ :organizationId, :homeProduct ] }
  validates :organizationId, presence: true
  validates :homeProduct, presence: true
end
