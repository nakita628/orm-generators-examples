# A Dashboards v2 board, apart from the Analytics Reports boards in Dashboard. Boards
# made before the split were copied here with their ids, so stars and insight
# pointers still name them. No relation, per the database rule.
#
# projectId:: The project that owns the board; only there can it be edited.
# description:: Free text under the board's name; null until a member writes one.
# createdById:: The member who created it; null for boards that predate authorship.
# scope:: Who sees it. Only the author changes it; a board with no author stays PROJECT.
# organizationId:: The owning project's organization, stamped when the board is first set to
#   ORGANIZATION; null before.
# homeProduct:: The product whose sidebar lists it: llm-ops, me, gateway or governance (ADR-002,
#   decision 8). Every board made before homes existed is llm-ops.
# myDashboardOfUserId:: The member whose own My dashboard this is, whatever it is named; null on every other
#   board. Rows made before the column are filled by dashboard:mark-my-dashboards.
# excludedOrigins:: Deprecated: unused since each widget query names its own sources (dashboards-v2 AC200,
#   2026-10-28); dropped in a later migration, once no serving release reads it.
# dataFrom:: Where every widget reads (ADR-003, decision 5): a project, a member's coding agents,
#   Gateway or Governance, as JSON; null on a board whose Data from was never picked.
class DashboardsV2 < ApplicationRecord
  self.table_name = "DashboardsV2"
  self.implicit_order_column = "createdAt"

  attribute :id, default: -> { Nanoid.generate }
  attribute :homeProduct, default: "llm-ops"
  alias_attribute :created_at, :createdAt
  alias_attribute :updated_at, :updatedAt

  enum :scope, { private: "PRIVATE", project: "PROJECT", organization: "ORGANIZATION" }, default: :project, prefix: true,
                                                                                         validate: true

  validates :projectId, presence: true
  validates :name, presence: true
end
